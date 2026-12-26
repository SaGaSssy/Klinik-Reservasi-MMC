import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// 07 - Registrasi Pasien
class RegistrasiScreen extends StatefulWidget {
  const RegistrasiScreen({super.key});

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nik = TextEditingController();
  final _hp = TextEditingController();
  final _email = TextEditingController();
  final _alamat = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  String? _jk;
  DateTime? _lahir;
  bool _setuju = false;
  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _nik, _hp, _email, _alamat, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Menampilkan isi kebijakan / ketentuan. Tombol "Saya Setuju" mencentang
  /// persetujuan secara otomatis.
  Future<void> _bacaKetentuan(
    String judulTeks,
    List<(String, String)> isi,
  ) async {
    final setuju = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (c, scroll) => Column(
          children: [
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  Text(judulTeks, style: judul(20)),
                  const SizedBox(height: 4),
                  Text(
                    '$namaKlinik • berlaku sejak Desember 2026',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final (sub, teks) in isi) ...[
                    Text(
                      sub,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      teks,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TombolUtama(
                  'Saya Setuju',
                  ikon: Icons.check,
                  onPressed: () => Navigator.pop(c, true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (setuju == true && mounted) setState(() => _setuju = true);
  }

  Future<void> _daftar() async {
    final valid = _form.currentState!.validate();
    if (!valid) return;
    if (!_setuju) {
      tampilPesan(
        context,
        'Setujui kebijakan privasi dan ketentuan layanan terlebih dahulu.',
        error: true,
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.instance.registerPasien(
        nama: _nama.text,
        nik: _nik.text,
        jenisKelamin: _jk!,
        tanggalLahir: DateFormat('yyyy-MM-dd').format(_lahir!),
        noHp: _hp.text,
        email: _email.text,
        alamat: _alamat.text,
        password: _pass.text,
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mata = IconButton(
      icon: Icon(
        _sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.muted,
      ),
      onPressed: () => setState(() => _sembunyi = !_sembunyi),
    );
    return Halaman(
      judul: 'Registrasi Pasien',
      sub: 'Lengkapi data diri sesuai KTP untuk pembuatan No. RM',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Kartu(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IsianBerlabel(
                  'Nama Lengkap',
                  child: TextFormField(
                    controller: _nama,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Siti Rahmawati',
                    ),
                    validator: (v) {
                      final w = Validasi.wajib(v, 'Nama lengkap');
                      if (w != null) return w;
                      return v!.trim().length < 3
                          ? 'Nama minimal 3 karakter'
                          : null;
                    },
                  ),
                ),
                IsianBerlabel(
                  'NIK (16 Digit)',
                  child: TextFormField(
                    controller: _nik,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    decoration: const InputDecoration(
                      hintText: '16 digit NIK',
                      counterText: '',
                    ),
                    validator: Validasi.nik,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: IsianBerlabel(
                        'Jenis Kelamin',
                        child: DropdownButtonFormField<String>(
                          initialValue: _jk,
                          hint: const Text('Pilih'),
                          items: const [
                            DropdownMenuItem(
                              value: 'Laki-laki',
                              child: Text('Laki-laki'),
                            ),
                            DropdownMenuItem(
                              value: 'Perempuan',
                              child: Text('Perempuan'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _jk = v),
                          validator: (v) =>
                              v == null ? 'Pilih jenis kelamin' : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: IsianBerlabel(
                        'Tanggal Lahir',
                        child: FormField<DateTime>(
                          validator: (_) =>
                              _lahir == null ? 'Pilih tanggal lahir' : null,
                          builder: (f) => InkWell(
                            onTap: () async {
                              final now = DateTime.now();
                              final t = await showDatePicker(
                                context: context,
                                initialDate: _lahir ?? DateTime(now.year - 25),
                                firstDate: DateTime(1900),
                                lastDate: now,
                              );
                              if (t != null) {
                                setState(() => _lahir = t);
                                f.didChange(t);
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                errorText: f.errorText,
                              ),
                              child: Text(
                                _lahir == null
                                    ? 'dd/mm/yyyy'
                                    : DateFormat('dd/MM/yyyy').format(_lahir!),
                                style: TextStyle(
                                  color: _lahir == null
                                      ? const Color(0xFF94A3B8)
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                IsianBerlabel(
                  'Nomor Telepon / WhatsApp',
                  child: TextFormField(
                    controller: _hp,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: '081234567890'),
                    validator: Validasi.noHp,
                  ),
                ),
                IsianBerlabel(
                  'Email',
                  child: TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                    ),
                    validator: Validasi.email,
                  ),
                ),
                IsianBerlabel(
                  'Alamat Lengkap',
                  child: TextFormField(
                    controller: _alamat,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Jl. Kesehatan No. 45, Kel. ...',
                    ),
                    validator: (v) => Validasi.wajib(v, 'Alamat'),
                  ),
                ),
                IsianBerlabel(
                  'Kata Sandi',
                  child: TextFormField(
                    controller: _pass,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      hintText: 'Minimal 8 karakter',
                      suffixIcon: mata,
                    ),
                    validator: Validasi.password,
                  ),
                ),
                IsianBerlabel(
                  'Konfirmasi Kata Sandi',
                  child: TextFormField(
                    controller: _pass2,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      hintText: 'Ulangi kata sandi',
                      suffixIcon: mata,
                    ),
                    validator: (v) =>
                        v != _pass.text ? 'Kata sandi tidak sama' : null,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _setuju,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _setuju = v ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        // Ketuk teks juga mencentang / menghapus centang.
                        onTap: () => setState(() => _setuju = !_setuju),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Saya telah membaca dan menyetujui Kebijakan Privasi '
                            'dan Ketentuan Layanan Medis $namaKlinik.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 40),
                  child: Wrap(
                    spacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: () => _bacaKetentuan(
                          'Kebijakan Privasi',
                          _kebijakanPrivasi,
                        ),
                        icon: const Icon(Icons.privacy_tip_outlined, size: 16),
                        label: const Text(
                          'Kebijakan Privasi',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _bacaKetentuan(
                          'Ketentuan Layanan Medis',
                          _ketentuanLayanan,
                        ),
                        icon: const Icon(Icons.description_outlined, size: 16),
                        label: const Text(
                          'Ketentuan Layanan',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TombolUtama(
                  'Daftar Akun',
                  ikon: Icons.arrow_forward,
                  loading: _loading,
                  onPressed: _daftar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _kebijakanPrivasi = <(String, String)>[
  (
    '1. Data yang Dikumpulkan',
    'Nama lengkap, NIK, jenis kelamin, tanggal lahir, nomor telepon, email, '
        'alamat, data anggota keluarga, keluhan, serta riwayat reservasi dan '
        'hasil pemeriksaan.',
  ),
  (
    '2. Tujuan Penggunaan',
    'Data dipakai untuk membuat nomor rekam medis, memproses reservasi dan '
        'nomor antrean, mengirim notifikasi dan pengingat jadwal, serta '
        'mendukung pemeriksaan oleh dokter.',
  ),
  (
    '3. Akses Data',
    'Pasien hanya dapat melihat datanya sendiri. Dokter hanya dapat melihat '
        'data pasien yang berobat kepadanya. Admin klinik mengelola data '
        'reservasi dan antrean. Data tidak dijual atau dibagikan ke pihak lain.',
  ),
  (
    '4. Penyimpanan & Keamanan',
    'Data disimpan di Google Firebase dengan akses yang dibatasi sesuai peran '
        '(pasien, dokter, admin). Kata sandi tidak disimpan dalam bentuk teks '
        'biasa.',
  ),
  (
    '5. Hak Pasien',
    'Pasien dapat memperbarui profil kapan saja dan dapat meminta penghapusan '
        'akun melalui admin klinik.',
  ),
];

const _ketentuanLayanan = <(String, String)>[
  (
    '1. Reservasi',
    'Reservasi dibuat sesuai jadwal praktik dan kuota dokter. Reservasi perlu '
        'divalidasi admin sebelum pasien dapat dipanggil.',
  ),
  (
    '2. Kehadiran',
    'Pasien diharapkan hadir minimal 15 menit sebelum jadwal. Pasien yang '
        'tidak hadir saat dipanggil dapat dilewati dan dipanggil kembali.',
  ),
  (
    '3. Perubahan & Pembatalan',
    'Reservasi dapat diubah atau dibatalkan selama belum dipanggil. Kuota yang '
        'dibatalkan akan tersedia kembali untuk pasien lain.',
  ),
  (
    '4. Kebenaran Data',
    'Pasien wajib mengisi data diri dan keluhan dengan benar. Aplikasi ini '
        'bukan pengganti layanan gawat darurat. Untuk keadaan darurat hubungi '
        '119 atau datang langsung ke IGD.',
  ),
];
