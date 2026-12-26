import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'daftar_reservasi_screen.dart';

/// 32 - Riwayat Kunjungan: semua antrean milik pasien, bisa dicari.
class RiwayatKunjunganScreen extends StatefulWidget {
  final UserProfile profil;
  const RiwayatKunjunganScreen({super.key, required this.profil});

  @override
  State<RiwayatKunjunganScreen> createState() => _RiwayatKunjunganScreenState();
}

class _RiwayatKunjunganScreenState extends State<RiwayatKunjunganScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Riwayat Kunjungan',
      sub: 'Kunjungan yang telah selesai diperiksa',
      kembali: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: KolomCari(
              hint: 'Cari dokter, poli, atau kode booking',
              onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Antrean>>(
              stream: DbService.instance.antreanPasien(widget.profil.uid),
              builder: (context, s) {
                if (s.hasError) return GagalMemuat(s.error!);
                if (!s.hasData) return const Memuat();
                final semua = s.data!.where((a) => a.selesai).toList();
                final list = semua
                    .where(
                      (a) =>
                          a.dokterNama.toLowerCase().contains(_cari) ||
                          a.poliNama.toLowerCase().contains(_cari) ||
                          a.kodeBooking.toLowerCase().contains(_cari) ||
                          a.pasienNama.toLowerCase().contains(_cari),
                    )
                    .toList();
                if (semua.isEmpty) {
                  return const StatusKosong(
                    ikon: Icons.history_rounded,
                    judul: 'Belum Ada Riwayat',
                    pesan: 'Jadwal atau riwayat kunjungan yang tersedia akan muncul di sini.',
                  );
                }
                if (list.isEmpty) {
                  return StatusKosong(
                    ikon: Icons.search_off,
                    judul: 'Tidak Ditemukan',
                    pesan: 'Tidak ada riwayat yang cocok dengan "$_cari".',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => i == 0
                      ? _Ringkasan(jumlah: semua.length)
                      : KartuReservasi(
                          antrean: list[i - 1],
                          profil: widget.profil,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu ringkasan jumlah kunjungan di atas daftar riwayat.
class _Ringkasan extends StatelessWidget {
  final int jumlah;
  const _Ringkasan({required this.jumlah});

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const KotakIkon(
            Icons.medical_information_outlined,
            ukuran: 44,
            bg: AppColors.selesaiSoft,
            fg: AppColors.selesai,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Kunjungan Selesai',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text('$jumlah kunjungan', style: judul(17)),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: AppColors.selesai),
        ],
      ),
    );
  }
}
