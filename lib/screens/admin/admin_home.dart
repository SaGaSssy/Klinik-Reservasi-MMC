import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import 'dasbor_admin_screen.dart';
import 'dokter_admin_screen.dart';
import 'lainnya_admin_screen.dart';
import 'layanan_admin_screen.dart';
import 'pasien_admin_screen.dart';

/// Navigasi utama admin: Dasbor, Pasien, Dokter, Reservasi, Lainnya.
class AdminHome extends StatefulWidget {
  final UserProfile profil;
  const AdminHome({super.key, required this.profil});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _tab = 0;

  void _ke(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final halaman = [
      DasborAdminScreen(profil: widget.profil, keTab: _ke),
      PasienAdminScreen(onKembali: () => _ke(0)),
      DokterAdminScreen(onKembali: () => _ke(0)),
      ReservasiAdminScreen(onKembali: () => _ke(0)),
      LainnyaAdminScreen(profil: widget.profil),
    ];
    // Tombol back HP di tab selain Dasbor kembali ke Dasbor dulu.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _ke(0);
      },
      child: Scaffold(
        body: IndexedStack(index: _tab, children: halaman),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _ke,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.space_dashboard_outlined),
                selectedIcon: Icon(Icons.space_dashboard),
                label: 'Dasbor',
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined),
                selectedIcon: Icon(Icons.groups),
                label: 'Pasien',
              ),
              NavigationDestination(
                icon: Icon(Icons.medical_services_outlined),
                selectedIcon: Icon(Icons.medical_services),
                label: 'Dokter',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note),
                label: 'Reservasi',
              ),
              NavigationDestination(
                icon: Icon(Icons.apps),
                selectedIcon: Icon(Icons.apps),
                label: 'Lainnya',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
