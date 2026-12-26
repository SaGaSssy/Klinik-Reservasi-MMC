import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'login_pasien_screen.dart';

/// Admin / Dokter • Autentikasi Internal (login dengan username atau email).
class LoginInternalScreen extends StatelessWidget {
  final String role;
  const LoginInternalScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final admin = role == Role.admin;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeaderMasuk(
              lencana: 'Portal Internal',
              judulBesar: admin ? 'Masuk Admin' : 'Masuk Dokter',
              sub: admin
                  ? 'Gunakan akun admin yang sudah disediakan.'
                  : 'Gunakan akun dokter yang dibuat oleh admin.',
              ikon: admin
                  ? Icons.admin_panel_settings_rounded
                  : Icons.medical_services_rounded,
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FormMasuk(
                  labelTombol: 'Masuk',
                  pakaiUsername: true,
                  onMasuk: (u, p) =>
                      AuthService.instance.loginInternal(u, p, role),
                  setelahMasuk: (c) =>
                      Navigator.of(c).popUntil((r) => r.isFirst),
                  ingatSaya: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Kartu(
                warna: AppColors.background,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        admin
                            ? 'Akun admin tidak dapat didaftarkan dari aplikasi. Hubungi pengelola klinik bila belum memiliki akun.'
                            : 'Username dan kata sandi dokter dibuat oleh admin klinik. Bisa juga masuk memakai email akun dokter.',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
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
