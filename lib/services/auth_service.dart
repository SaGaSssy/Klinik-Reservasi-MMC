import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/models.dart';

/// Login, registrasi, OTP email, kata sandi, dan profil pengguna.
///
/// Sesi login disimpan otomatis oleh Firebase Auth di perangkat, sehingga
/// pengguna tetap masuk setelah aplikasi ditutup (persistent login).
class AuthService {
  AuthService._();
  static final instance = AuthService._();

  /// Bisa diganti untuk pengujian.
  FirebaseAuth? authOverride;
  FirebaseFirestore? firestoreOverride;
  FirebaseAuth get _auth => authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => firestoreOverride ?? FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get userSaatIni => _auth.currentUser;

  Stream<UserProfile?> profileStream(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? UserProfile.fromDoc(d) : null);

  /// Login pasien dengan email. Akun staf ditolak di portal pasien.
  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final d = await _db.collection('users').doc(cred.user!.uid).get();
    final role = d.data()?['role'];
    if (role != null && role != Role.pasien) {
      await _auth.signOut();
      throw Exception('Akun staf klinik masuk lewat Portal Internal.');
    }
  }

  /// Login portal internal (admin / dokter) dengan username atau email.
  Future<void> loginInternal(
    String usernameAtauEmail,
    String password,
    String role,
  ) async {
    var email = usernameAtauEmail.trim();
    if (!email.contains('@')) {
      final u = await _db
          .collection('usernames')
          .doc(email.toLowerCase())
          .get();
      final e = u.data()?['email'] as String?;
      if (e == null) throw Exception('Username atau kata sandi salah.');
      email = e;
    }
    final UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // Pesan digabung demi keamanan (tidak membocorkan username valid).
      if (!usernameAtauEmail.contains('@') &&
          (e.code == 'invalid-credential' ||
              e.code == 'wrong-password' ||
              e.code == 'user-not-found')) {
        throw Exception('Username atau kata sandi salah.');
      }
      rethrow;
    }
    final d = await _db.collection('users').doc(cred.user!.uid).get();
    final data = d.data();
    if (data?['role'] != role) {
      await _auth.signOut();
      throw Exception(
        role == Role.admin
            ? 'Akun ini bukan akun admin.'
            : 'Akun ini bukan akun dokter.',
      );
    }
    if (data?['aktif'] == false) {
      await _auth.signOut();
      throw Exception('Akun dinonaktifkan. Hubungi admin klinik.');
    }
  }

  Future<String> _nomorRmBaru(Transaction tx) async {
    final tahun = DateTime.now().year;
    final ref = _db.collection('counter').doc('rm_$tahun');
    final c = await tx.get(ref);
    final n = ((c.data()?['nilai'] ?? 0) as int) + 1;
    tx.set(ref, {'nilai': n});
    return 'RM-$tahun-${n.toString().padLeft(4, '0')}';
  }

  /// Menjalankan transaksi yang memakai nomor RM baru (admin: Tambah Pasien,
  /// pasien: Anggota Keluarga).
  Future<void> denganNomorRm(
    void Function(Transaction tx, String noRm) tulis,
  ) => _db.runTransaction((tx) async => tulis(tx, await _nomorRmBaru(tx)));

  /// Registrasi hanya untuk pasien. Akun admin dibuat langsung di
  /// Firebase Console (lihat README). Nomor rekam medis dibuat otomatis.
  /// Setelah daftar, pasien wajib memasukkan kode OTP dari email.
  Future<void> registerPasien({
    required String nama,
    required String nik,
    required String jenisKelamin,
    required String tanggalLahir,
    required String noHp,
    required String email,
    required String alamat,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await cred.user!.updateDisplayName(nama.trim());
      await _buatProfilPasien(
        cred.user!.uid,
        nama: nama,
        nik: nik,
        jenisKelamin: jenisKelamin,
        tanggalLahir: tanggalLahir,
        noHp: noHp,
        email: email,
        alamat: alamat,
        perluOtp: true,
      );
    } catch (_) {
      // Profil gagal dibuat: hapus akun agar email bisa dipakai ulang.
      await cred.user?.delete();
      rethrow;
    }
  }

  Future<void> _buatProfilPasien(
    String uid, {
    required String nama,
    String nik = '',
    String jenisKelamin = '',
    String tanggalLahir = '',
    required String noHp,
    required String email,
    required String alamat,
    required bool perluOtp,
  }) async {
    final userRef = _db.collection('users').doc(uid);
    await _db.runTransaction((tx) async {
      final noRm = await _nomorRmBaru(tx);
      tx.set(userRef, {
        'nama': nama.trim(),
        'nik': nik.trim(),
        'jenisKelamin': jenisKelamin,
        'tanggalLahir': tanggalLahir,
        'noHp': noHp.trim(),
        'email': email.trim(),
        'alamat': alamat.trim(),
        'role': Role.pasien,
        'noRm': noRm,
        'emailTerverifikasi': !perluOtp,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// "Lengkapi Profil Pasien": akun login yang belum punya profil.
  Future<void> lengkapiProfil({
    required String nama,
    required String noHp,
    required String alamat,
  }) {
    final u = _auth.currentUser!;
    return _buatProfilPasien(
      u.uid,
      nama: nama,
      noHp: noHp,
      email: u.email ?? '',
      alamat: alamat,
      perluOtp: true,
    );
  }

  // ---------------- OTP email ----------------

  String _hash(String kode, String uid) =>
      sha256.convert(utf8.encode('$uid:$kode')).toString();

  /// Membuat kode OTP 6 digit lalu mengirimnya lewat EmailJS ke email pasien
  /// yang diisi saat registrasi (`to_email`). Gmail yang terhubung ke EmailJS
  /// hanya menjadi pengirim. Kode tidak pernah dikembalikan ke layar.
  Future<void> kirimOtp(UserProfile p) async {
    if (!Konfig.otpLewatEmail) {
      throw Exception('Layanan email OTP belum diatur. Hubungi admin klinik.');
    }
    final tujuan = p.email.trim();
    if (tujuan.isEmpty) {
      throw Exception('Email akun tidak ditemukan. Silakan daftar ulang.');
    }
    final kode = (Random.secure().nextInt(900000) + 100000).toString();
    final ref = _db.collection('otp').doc(p.uid);
    // Kode baru menggantikan kode lama, jadi kode sebelumnya otomatis hangus.
    await ref.set({
      'hash': _hash(kode, p.uid),
      'kadaluarsa': Timestamp.fromDate(
        DateTime.now().add(Konfig.masaBerlakuOtp),
      ),
      'percobaan': 0,
    });
    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'service_id': Konfig.emailjsServiceId,
              'template_id': Konfig.emailjsTemplateId,
              'user_id': Konfig.emailjsPublicKey,
              if (Konfig.emailjsPrivateKey.isNotEmpty)
                'accessToken': Konfig.emailjsPrivateKey,
              'template_params': {
                'to_email': tujuan,
                'to_name': p.nama,
                'otp': kode,
                'menit': Konfig.masaBerlakuOtp.inMinutes,
              },
            }),
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      await ref.delete();
      throw Exception(
        'Gagal mengirim email OTP. Periksa koneksi internet lalu coba lagi.',
      );
    }
    if (res.statusCode != 200) {
      await ref.delete();
      throw Exception(_pesanGagalEmail(res.statusCode, res.body));
    }
  }

  static String _pesanGagalEmail(int status, String body) {
    final b = body.toLowerCase();
    if (b.contains('non-browser')) {
      return 'Gagal mengirim email OTP: aktifkan "Allow EmailJS API for '
          'non-browser applications" di EmailJS (Account → Security).';
    }
    if (b.contains('recipient')) {
      return 'Gagal mengirim email OTP: kolom "To Email" di template EmailJS '
          'harus diisi {{to_email}}.';
    }
    if (status == 429 || b.contains('limit')) {
      return 'Gagal mengirim email OTP: batas kiriman email tercapai. '
          'Coba lagi nanti.';
    }
    return 'Gagal mengirim email OTP ($status). Coba lagi beberapa saat.';
  }

  Future<void> verifikasiOtp(String uid, String kode) async {
    final ref = _db.collection('otp').doc(uid);
    final d = await ref.get();
    final m = d.data();
    if (m == null) {
      throw Exception('Kode OTP belum dikirim. Tekan "Kirim Ulang OTP".');
    }
    final percobaan = (m['percobaan'] ?? 0) as int;
    if (percobaan >= 5) {
      throw Exception('Terlalu banyak percobaan. Kirim ulang kode OTP.');
    }
    final exp = (m['kadaluarsa'] as Timestamp).toDate();
    if (DateTime.now().isAfter(exp)) {
      throw Exception('Kode OTP kedaluwarsa. Kirim ulang kode.');
    }
    if (m['hash'] != _hash(kode, uid)) {
      await ref.update({'percobaan': percobaan + 1});
      throw Exception('Kode OTP salah.');
    }
    await _db.collection('users').doc(uid).update({'emailTerverifikasi': true});
    await ref.delete();
  }

  // ---------------- Kata sandi ----------------

  Future<void> kirimResetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// 11 - Atur ulang kata sandi untuk pengguna yang sedang login.
  Future<void> ubahKataSandi(String lama, String baru) async {
    final u = _auth.currentUser!;
    final cred = EmailAuthProvider.credential(email: u.email!, password: lama);
    await u.reauthenticateWithCredential(cred);
    await u.updatePassword(baru);
  }

  // ---------------- Akun dokter (dibuat admin) ----------------

  /// Membuat akun login baru tanpa mengeluarkan admin: memakai instance
  /// Firebase kedua yang khusus dipakai untuk membuat akun.
  Future<String> buatAkunLogin(String email, String password) async {
    FirebaseApp app;
    try {
      app = Firebase.app('pembuat-akun');
    } catch (_) {
      app = await Firebase.initializeApp(
        name: 'pembuat-akun',
        options: Firebase.app().options,
      );
    }
    final auth2 = FirebaseAuth.instanceFor(app: app);
    final cred = await auth2.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    await auth2.signOut();
    return uid;
  }

  Future<bool> usernameTersedia(String username, {String? kecualiUid}) async {
    final d = await _db
        .collection('usernames')
        .doc(username.toLowerCase())
        .get();
    return !d.exists || (kecualiUid != null && d.data()?['uid'] == kecualiUid);
  }

  // ---------------- Profil ----------------

  Future<void> updateProfil(
    String uid, {
    required String nama,
    required String noHp,
    required String alamat,
  }) => _db.collection('users').doc(uid).update({
    'nama': nama.trim(),
    'noHp': noHp.trim(),
    'alamat': alamat.trim(),
  });

  Future<void> updateData(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  Future<void> logout() => _auth.signOut();

  /// Pesan error dalam Bahasa Indonesia.
  static String pesanError(Object e) {
    if (e is FirebaseAuthException) {
      if ('${e.message}'.contains('CONFIGURATION_NOT_FOUND') ||
          e.code == 'operation-not-allowed') {
        return 'Login Email/Password belum diaktifkan di Firebase Console '
            '(Authentication → Sign-in method).';
      }
      return switch (e.code) {
        'invalid-email' => 'Format email tidak valid.',
        // Sengaja digabung (tidak menyebut mana yang salah) demi keamanan:
        // mencegah orang lain menebak email yang terdaftar.
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Email atau kata sandi salah.',
        'email-already-in-use' => 'Email sudah terdaftar.',
        'weak-password' => 'Kata sandi terlalu lemah.',
        'requires-recent-login' =>
          'Silakan keluar lalu masuk kembali, kemudian ulangi.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'network-request-failed' => 'Tidak ada koneksi internet.',
        _ => e.message ?? 'Terjadi kesalahan (${e.code}).',
      };
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Akses ditolak. Silakan masuk kembali.';
      }
      if (e.code == 'unavailable') return 'Tidak ada koneksi internet.';
      return e.message ?? 'Terjadi kesalahan (${e.code}).';
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}
