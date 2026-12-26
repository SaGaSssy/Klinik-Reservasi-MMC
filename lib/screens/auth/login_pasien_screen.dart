import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'lupa_sandi_screen.dart';
import 'registrasi_screen.dart';

/// 06 - Login Pasien
class LoginPasienScreen extends StatelessWidget {
  const LoginPasienScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeaderMasuk(
              lencana: 'Portal Pasien',
              judulBesar: 'Selamat Datang',
              sub: 'Masuk untuk membuat reservasi dan memantau antrean di klinik.',
              ikon: Icons.favorite_rounded,
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FormMasuk(
                  labelTombol: 'Login Pasien',
                  onMasuk: AuthService.instance.login,
                  setelahMasuk: (c) =>
                      Navigator.of(c).popUntil((r) => r.isFirst),
                ),
              ),
            ),
            const _KeunggulanSingkat(),
            const SizedBox(height: 20),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrasiScreen()),
                ),
                child: const Text.rich(
                  TextSpan(
                    text: 'Belum punya akun pasien? ',
                    style: TextStyle(color: AppColors.muted),
                    children: [
                      TextSpan(
                        text: 'Daftar Akun',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// Tiga keunggulan singkat di bawah form (ikon + teks).
class _KeunggulanSingkat extends StatelessWidget {
  const _KeunggulanSingkat();

  @override
  Widget build(BuildContext context) {
    const isi = [
      (Icons.event_available_rounded, 'Reservasi\nOnline'),
      (Icons.confirmation_number_outlined, 'Nomor Antrean\nOtomatis'),
      (Icons.notifications_active_outlined, 'Pengingat\nJadwal'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final (ikon, teks) in isi)
            Expanded(
              child: Column(
                children: [
                  KotakIkon(ikon, ukuran: 40),
                  const SizedBox(height: 8),
                  Text(
                    teks,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Kartu form login (email + kata sandi) dipakai pasien dan admin.
class FormMasuk extends StatefulWidget {
  final String labelTombol;
  final Future<void> Function(String email, String pass) onMasuk;
  final void Function(BuildContext) setelahMasuk;
  final Widget? tambahan;
  final bool pakaiUsername;

  /// Tampilkan kotak centang "Ingat saya" (portal internal).
  final bool ingatSaya;
  const FormMasuk({
    super.key,
    required this.labelTombol,
    required this.onMasuk,
    required this.setelahMasuk,
    this.tambahan,
    this.pakaiUsername = false,
    this.ingatSaya = false,
  });

  @override
  State<FormMasuk> createState() => _FormMasukState();
}

class _FormMasukState extends State<FormMasuk> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _sembunyi = true;
  bool _loading = false;
  bool _ingat = true;

  static const _kunciUsername = 'username_tersimpan';

  @override
  void initState() {
    super.initState();
    if (widget.ingatSaya) {
      SharedPreferences.getInstance().then((p) {
        final u = p.getString(_kunciUsername);
        if (u != null && mounted && _email.text.isEmpty) _email.text = u;
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.onMasuk(_email.text, _pass.text);
      if (widget.ingatSaya) {
        final p = await SharedPreferences.getInstance();
        await p.setBool('ingat_saya', _ingat);
        if (_ingat) {
          await p.setString(_kunciUsername, _email.text.trim());
        } else {
          await p.remove(_kunciUsername);
        }
      }
      if (mounted) widget.setelahMasuk(context);
    } catch (e) {
      if (mounted) tampilPesan(context, AuthService.pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _lupa() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => LupaKataSandiScreen(emailAwal: _email.text.trim()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Masuk ke Akun', style: judul(18)),
            const SizedBox(height: 4),
            const Text(
              'Isi data di bawah untuk melanjutkan.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            IsianBerlabel(
              widget.pakaiUsername ? 'Username' : 'Email',
              child: TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: widget.pakaiUsername
                      ? 'Masukkan username'
                      : 'Masukkan email',
                  prefixIcon: Icon(
                    widget.pakaiUsername
                        ? Icons.person_outline_rounded
                        : Icons.mail_outline_rounded,
                  ),
                ),
                validator: widget.pakaiUsername
                    ? (v) => Validasi.wajib(v, 'Username')
                    : Validasi.email,
              ),
            ),
            IsianBerlabel(
              'Kata Sandi',
              child: TextFormField(
                controller: _pass,
                obscureText: _sembunyi,
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _sembunyi
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                    ),
                    onPressed: () => setState(() => _sembunyi = !_sembunyi),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                onFieldSubmitted: (_) => _masuk(),
              ),
            ),
            if (!widget.pakaiUsername)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _lupa,
                  child: const Text(
                    'Lupa Kata Sandi?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            if (widget.ingatSaya)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _ingat = !_ingat),
                child: Row(
                  children: [
                    Checkbox(
                      value: _ingat,
                      activeColor: AppColors.primary,
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) => setState(() => _ingat = v ?? false),
                    ),
                    const Text(
                      'Ingat saya',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            if (widget.tambahan != null) widget.tambahan!,
            const SizedBox(height: 18),
            TombolUtama(
              widget.labelTombol,
              ikon: Icons.arrow_forward,
              loading: _loading,
              onPressed: _masuk,
            ),
          ],
        ),
      ),
    );
  }
}
