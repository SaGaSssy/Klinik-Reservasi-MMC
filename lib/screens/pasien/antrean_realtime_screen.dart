import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'beranda_pasien.dart';
import 'tiket_screen.dart';

/// 30 - Antrean Real-Time (tab Antrean)
class AntreanRealtimeScreen extends StatelessWidget {
  final UserProfile profil;
  const AntreanRealtimeScreen({super.key, required this.profil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Antrean>>(
          stream: DbService.instance.antreanPasien(profil.uid),
          builder: (context, s) {
            if (s.hasError) {
              return Column(children: [_judul(), GagalMemuat(s.error!)]);
            }
            if (!s.hasData) return Column(children: [_judul(), const Memuat()]);
            final a = antreanTerdekat(s.data!);
            if (a == null) {
              return Column(
                children: [
                  _judul(),
                  const StatusKosong(
                    ikon: Icons.confirmation_number_outlined,
                    judul: 'Belum Ada Antrean',
                    pesan: 'Buat reservasi terlebih dahulu untuk memantau antrean secara real-time.',
                  ),
                ],
              );
            }
            return PantauAntrean(antrean: a);
          },
        ),
      ),
    );
  }

  Widget _judul() =>
      const HeaderHalaman(judul: 'Antrean Real-Time', kembali: false);
}

/// Tampilan pantau antrean untuk satu reservasi.
class PantauAntrean extends StatelessWidget {
  final Antrean antrean;
  final bool denganKembali;
  const PantauAntrean({
    super.key,
    required this.antrean,
    this.denganKembali = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Antrean?>(
      stream: DbService.instance.antreanStream(antrean.id),
      initialData: antrean,
      builder: (context, sa) {
        final a = sa.data ?? antrean;
        return StreamBuilder<InfoSesi>(
          stream: DbService.instance.sesiStream(a.sesiId),
          builder: (context, s) {
            final info = s.data ?? const InfoSesi();
            final depan = (a.nomor - info.dipanggil - 1).clamp(0, 999);
            final kodeDipanggil = info.dipanggil == 0
                ? '—'
                : 'A-${info.dipanggil.toString().padLeft(2, '0')}';
            final menunggu = a.aktif && a.status == StatusAntrean.terdaftar;
            final dipanggil = a.status == StatusAntrean.dipanggil;
            // Kemajuan antrean untuk bilah progres (hanya tampilan).
            final kemajuan = a.nomor <= 0
                ? 0.0
                : (info.dipanggil / a.nomor).clamp(0.0, 1.0).toDouble();
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                HeaderHalaman(
                  judul: 'Antrean Real-Time',
                  sub: 'Diperbarui otomatis',
                  kembali: denganKembali,
                  aksi: const _LencanaLive(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Kartu nomor yang sedang dipanggil.
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.splash, AppColors.primaryDark],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x330D9488),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.campaign_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Sedang Dipanggil • ${a.poliNama}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              kodeDipanggil,
                              style: mono(48, color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x26FFFFFF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${formatTanggalPendek(a.tanggal)} • ${a.dokterNama}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Kartu nomor milik pasien.
                      Kartu(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const KotakIkon(
                                  Icons.confirmation_number_outlined,
                                  ukuran: 36,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text('Antrean Anda', style: judul(15)),
                                ),
                                StatusBadge(a.status),
                              ],
                            ),
                            const SizedBox(height: 18),
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _Angka(
                                      label: 'Nomor Anda',
                                      nilai: a.kode,
                                      warna: AppColors.primary,
                                    ),
                                  ),
                                  const VerticalDivider(
                                    color: AppColors.border,
                                    width: 24,
                                  ),
                                  Expanded(
                                    child: _Angka(
                                      label: 'Pasien di Depan',
                                      nilai: menunggu ? '$depan' : '0',
                                      warna: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (menunggu) ...[
                              const SizedBox(height: 18),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: kemajuan,
                                  minHeight: 8,
                                  backgroundColor: AppColors.soft,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Icon(
                                  menunggu
                                      ? Icons.timer_outlined
                                      : Icons.info_outline_rounded,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  a.status == StatusAntrean.terdaftar
                                      ? 'Estimasi Waktu Tunggu'
                                      : 'Status',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Spacer(),
                                switch (a.status) {
                                  StatusAntrean.terdaftar => Lencana(
                                    '~${depan * 7} Menit',
                                    bg: AppColors.terdaftarSoft,
                                    fg: AppColors.terdaftar,
                                  ),
                                  StatusAntrean.dipanggil => const Lencana(
                                    'Giliran Anda!',
                                    bg: AppColors.dipanggilSoft,
                                    fg: AppColors.dipanggil,
                                  ),
                                  _ => const Lencana(
                                    'Selesai',
                                    bg: AppColors.selesaiSoft,
                                    fg: AppColors.selesai,
                                  ),
                                },
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (dipanggil) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.dipanggilSoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.campaign_rounded,
                                color: AppColors.dipanggil,
                                size: 28,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Nomor Anda sedang dipanggil. Silakan menuju ruang pemeriksaan.',
                                  style: TextStyle(
                                    color: AppColors.dipanggil,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TombolLembut(
                              'Perbarui Status',
                              ikon: Icons.refresh,
                              onPressed: () => tampilPesan(
                                context,
                                'Status antrean diperbarui otomatis secara real-time.',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                foregroundColor: AppColors.text,
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TiketScreen(antreanId: a.id),
                                ),
                              ),
                              icon: const Icon(Icons.qr_code_2, size: 18),
                              label: const Text('Lihat Tiket'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Angka besar dengan label kecil di atasnya.
class _Angka extends StatelessWidget {
  final String label;
  final String nilai;
  final Color warna;
  const _Angka({required this.label, required this.nilai, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(nilai, style: mono(28, color: warna)),
        ),
      ],
    );
  }
}

/// Lencana "Live" dengan titik hijau.
class _LencanaLive extends StatelessWidget {
  const _LencanaLive();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.selesaiSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF22C55E),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Live',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.selesai,
            ),
          ),
        ],
      ),
    );
  }
}
