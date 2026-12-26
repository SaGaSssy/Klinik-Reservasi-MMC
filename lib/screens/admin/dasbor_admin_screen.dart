import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/db_service.dart';
import '../../theme.dart';
import '../../widgets/data_klinik.dart';
import '../../widgets/ui.dart';
import '../pasien/profil_pasien_screen.dart';
import 'antrean_admin_screen.dart';

/// 36 - Dasbor Admin: ringkasan total data dan jumlah antrean per status.
class DasborAdminScreen extends StatelessWidget {
  final UserProfile profil;
  final ValueChanged<int> keTab;
  const DasborAdminScreen({
    super.key,
    required this.profil,
    required this.keTab,
  });

  void _keAntrean(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AntreanAdminScreen(kembali: true)),
  );

  @override
  Widget build(BuildContext context) {
    final hariIni = formatYmd(DateTime.now());
    return Scaffold(
      body: AliranSegar<List<Antrean>>(
        sumber: () => DbService.instance.semuaAntrean(),
        builder: (context, sa) {
          return StreamBuilder<List<UserProfile>>(
            stream: DbService.instance.pasienStream(),
            builder: (context, sp) {
              final antrean = sa.data;
              final pasien = sp.data;
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Header(onKeluar: () => keluarAkun(context)),
                  if (sa.hasError) GagalMemuat(sa.error!),
                  if (antrean == null || pasien == null)
                    const Memuat()
                  else
                    DataKlinik(
                      semua: true,
                      builder: (context, k) {
                        final hariIniList = antrean
                            .where((a) => a.tanggal == hariIni && !a.batal)
                            .toList();
                        int status(String s) =>
                            antrean.where((a) => a.status == s).length;
                        final pasienBaru = pasien.length;
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Grid(
                                children: [
                                  _Stat(
                                    'Total Pasien',
                                    ikon: Icons.people_alt_outlined,
                                    '${pasien.length}',
                                    catatan: '$pasienBaru terdaftar',
                                    onTap: () => keTab(1),
                                  ),
                                  _Stat(
                                    'Total Dokter',
                                    ikon: Icons.medical_services_outlined,
                                    '${k.dokter.length}',
                                    catatan:
                                        '${k.poli.length} poli • ${k.jadwal.length} jadwal',
                                    onTap: () => keTab(2),
                                  ),
                                  _Stat(
                                    'Reservasi Hari Ini',
                                    ikon: Icons.event_note_outlined,
                                    '${hariIniList.length}',
                                    catatan:
                                        '${antrean.length} total reservasi',
                                    warna: AppColors.primary,
                                    onTap: () => keTab(3),
                                  ),
                                  _Stat(
                                    'Antrean Aktif',
                                    ikon: Icons.groups_2_outlined,
                                    '${status(StatusAntrean.terdaftar) + status(StatusAntrean.dipanggil)}',
                                    catatan: 'menunggu & dipanggil',
                                    warna: AppColors.dipanggil,
                                    onTap: () => _keAntrean(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const JudulBagian('Antrean per Status'),
                              Row(
                                children: [
                                  for (final s in StatusAntrean.semua) ...[
                                    Expanded(
                                      child: _KotakStatus(
                                        status: s,
                                        jumlah: status(s),
                                        hariIni: hariIniList
                                            .where((a) => a.status == s)
                                            .length,
                                      ),
                                    ),
                                    if (s != StatusAntrean.selesai)
                                      const SizedBox(width: 12),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 16),
                              _Grafik(antrean: antrean),
                              const SizedBox(height: 16),
                              _StatPoli(k: k, antrean: antrean),
                              const SizedBox(height: 16),
                              JudulBagian(
                                'Antrean Terbaru',
                                aksi: 'Kelola',
                                onAksi: () => _keAntrean(context),
                              ),
                              ..._terbaru(antrean),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<Widget> _terbaru(List<Antrean> antrean) {
    final list = [...antrean]
      ..sort(
        (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
          a.createdAt ?? DateTime(2000),
        ),
      );
    if (list.isEmpty) {
      return [
        const StatusKosong(
          ikon: Icons.event_busy_outlined,
          judul: 'Belum Ada Antrean',
          pesan: 'Reservasi pasien akan tampil di sini.',
        ),
      ];
    }
    final dipanggil = KartuAntreanAdmin.petaDipanggil(antrean);
    return [
      for (final a in list.take(3)) ...[
        KartuAntreanAdmin(antrean: a, terkunciOleh: dipanggil[a.sesiId]),
        const SizedBox(height: 12),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onKeluar;
  const _Header({required this.onKeluar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        12,
        26,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.splash, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Administrator Klinik',
                  style: TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dasbor $namaKlinik',
                  style: judul(
                    20,
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: Color(0xE6FFFFFF),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        DateFormat(
                          'EEEE, d MMMM yyyy',
                          'id_ID',
                        ).format(DateTime.now()),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: onKeluar,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0x26FFFFFF),
            ),
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  final List<Widget> children;
  const _Grid({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox(),
                ),
              ],
            ),
          ),
          if (i + 2 < children.length) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String nilai;
  final String catatan;
  final Color warna;
  final IconData ikon;
  final VoidCallback? onTap;
  const _Stat(
    this.label,
    this.nilai, {
    required this.ikon,
    this.catatan = '',
    this.warna = AppColors.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final aksen = warna == AppColors.text ? AppColors.primary : warna;
    return Kartu(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KotakIkon(
                ikon,
                ukuran: 36,
                bg: aksen.withValues(alpha: 0.12),
                fg: aksen,
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_outward_rounded,
                size: 16,
                color: AppColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            nilai,
            style: judul(24, color: warna, weight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            catatan,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _KotakStatus extends StatelessWidget {
  final String status;
  final int jumlah;
  final int hariIni;
  const _KotakStatus({
    required this.status,
    required this.jumlah,
    required this.hariIni,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = StatusBadge.warna(status);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: status == StatusAntrean.dipanggil
            ? Border.all(color: const Color(0xFFF59E0B), width: 1.2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(StatusBadge.ikon(status), size: 20, color: fg),
          const SizedBox(height: 8),
          Text(
            '$jumlah',
            style: judul(22, color: fg, weight: FontWeight.w700),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              StatusAntrean.label(status),
              style: TextStyle(
                fontSize: 12,
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$hariIni hari ini',
            style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

/// Grafik batang kunjungan 6 hari terakhir (termasuk hari ini).
class _Grafik extends StatelessWidget {
  final List<Antrean> antrean;
  const _Grafik({required this.antrean});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hari = [for (var i = 5; i >= 0; i--) now.subtract(Duration(days: i))];
    final jumlah = [
      for (final h in hari)
        antrean.where((a) => a.tanggal == formatYmd(h)).length,
    ];
    final maks = jumlah.fold<int>(1, (m, v) => v > m ? v : m);
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const KotakIkon(Icons.bar_chart_rounded, ukuran: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Grafik Kunjungan Harian', style: judul(15)),
              ),
              const Lencana('6 Hari'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < hari.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${jumlah[i]}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height: 8 + 80 * jumlah[i] / maks,
                            decoration: BoxDecoration(
                              gradient: i == hari.length - 1
                                  ? const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppColors.splash,
                                        AppColors.primaryDark,
                                      ],
                                    )
                                  : null,
                              color: i == hari.length - 1
                                  ? null
                                  : AppColors.soft,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('EEE', 'id_ID').format(hari[i]),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: i == hari.length - 1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == hari.length - 1
                                  ? AppColors.primary
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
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

/// Kuota harian per poli: jumlah reservasi dibanding kuota, bisa dilihat
/// untuk hari ini sampai 6 hari ke depan.
class _StatPoli extends StatefulWidget {
  final Katalog k;
  final List<Antrean> antrean;
  const _StatPoli({required this.k, required this.antrean});

  @override
  State<_StatPoli> createState() => _StatPoliState();
}

class _StatPoliState extends State<_StatPoli> {
  int _geser = 0; // 0 = hari ini, 1 = besok, dst.

  @override
  Widget build(BuildContext context) {
    final k = widget.k;
    final now = DateTime.now();
    final hari = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: _geser));
    final tgl = formatYmd(hari);
    final libur = k.tanggalLibur.contains(tgl);
    final isiHari = widget.antrean
        .where((a) => a.tanggal == tgl && !a.batal)
        .toList();
    final baris = <(String, int, int)>[];
    if (!libur) {
      for (final p in k.poli) {
        final kuota = k.jadwal
            .where((j) => j.poliId == p.id && j.weekdays.contains(hari.weekday))
            .fold<int>(0, (s, j) => s + j.kuota);
        final isi = isiHari.where((a) => a.poliNama == p.nama).length;
        if (kuota > 0 || isi > 0) baris.add((p.nama, isi, kuota));
      }
    }
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const KotakIkon(Icons.local_hospital_outlined, ukuran: 34),
              const SizedBox(width: 10),
              Expanded(child: Text('Kuota Harian Poli', style: judul(15))),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < 7; i++) ...[
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      i == 0
                          ? 'Hari Ini'
                          : i == 1
                          ? 'Besok'
                          : DateFormat('EEE, d MMM', 'id_ID').format(
                              DateTime(
                                now.year,
                                now.month,
                                now.day,
                              ).add(Duration(days: i)),
                            ),
                    ),
                    selected: _geser == i,
                    selectedColor: AppColors.soft,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _geser == i ? AppColors.primary : AppColors.muted,
                    ),
                    onSelected: (_) => setState(() => _geser = i),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(hari),
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          if (libur)
            const Text(
              'Klinik libur pada tanggal ini.',
              style: TextStyle(color: AppColors.danger, fontSize: 13),
            )
          else if (baris.isEmpty)
            const Text(
              'Tidak ada jadwal praktik pada tanggal ini.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            )
          else
            for (final (nama, isi, kuota) in baris) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(nama, style: const TextStyle(fontSize: 13)),
                  ),
                  Text(
                    '$isi / $kuota terisi • sisa ${(kuota - isi).clamp(0, 9999)}',
                    style: mono(
                      12,
                      color: isi >= kuota && kuota > 0
                          ? AppColors.danger
                          : AppColors.muted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: kuota == 0 ? 0 : (isi / kuota).clamp(0, 1),
                  minHeight: 7,
                  color: isi >= kuota && kuota > 0
                      ? AppColors.danger
                      : AppColors.primary,
                  backgroundColor: const Color(0xFFF1F5F9),
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
