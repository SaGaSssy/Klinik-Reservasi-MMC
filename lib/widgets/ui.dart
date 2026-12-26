import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// Komponen UI bersama yang mengikuti desain Figma.

class TombolKembali extends StatelessWidget {
  final VoidCallback? onTap;
  const TombolKembali({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => Navigator.maybePop(context),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.arrow_back, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

/// Header bergradasi teal untuk halaman masuk (pasien & internal).
class HeaderMasuk extends StatelessWidget {
  final String lencana;
  final String judulBesar;
  final String sub;
  final IconData ikon;
  const HeaderMasuk({
    super.key,
    required this.lencana,
    required this.judulBesar,
    required this.sub,
    this.ikon = Icons.local_hospital_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 56),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.splash, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Material(
                  color: const Color(0x26FFFFFF),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.maybePop(context),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Lencana(lencana, bg: const Color(0x26FFFFFF), fg: Colors.white),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaKlinik.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const Text(
                        namaLengkapKlinik,
                        style: TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        judulBesar,
                        style: judul(
                          26,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sub,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(ikon, color: Colors.white, size: 34),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Petak tanggal kecil (angka hari + bulan) untuk kartu jadwal/riwayat.
/// [ymd] berformat yyyy-MM-dd.
class PetakTanggal extends StatelessWidget {
  final String ymd;
  final Color bg;
  final Color fg;
  const PetakTanggal(
    this.ymd, {
    super.key,
    this.bg = AppColors.soft,
    this.fg = AppColors.primary,
  });

  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final t = DateTime.tryParse(ymd);
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            t == null ? '-' : '${t.day}',
            style: judul(20, color: fg, weight: FontWeight.w700),
          ),
          Text(
            t == null ? '' : _bulan[t.month - 1],
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris kecil ikon + teks abu-abu (info di dalam kartu).
class InfoIkon extends StatelessWidget {
  final IconData ikon;
  final String teks;
  const InfoIkon(this.ikon, this.teks, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(ikon, size: 14, color: AppColors.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              teks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Isi satu layar penuh (boleh memakai Spacer) yang tetap bisa digulir saat
/// keyboard muncul, sehingga tidak terjadi "BOTTOM OVERFLOWED".
class LayarGulir extends StatelessWidget {
  final Widget child;
  const LayarGulir({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}

/// Header halaman: tombol kembali (opsional), judul, subjudul, aksi kanan.
class HeaderHalaman extends StatelessWidget {
  final String judul;
  final String? sub;
  final bool kembali;
  final Widget? aksi;

  /// Aksi tombol kembali; bawaan menutup halaman (Navigator.maybePop).
  final VoidCallback? onKembali;
  const HeaderHalaman({
    super.key,
    required this.judul,
    this.sub,
    this.kembali = true,
    this.aksi,
    this.onKembali,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          if (kembali) ...[
            TombolKembali(onTap: onKembali),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: judul_(20)),
                if (sub != null)
                  Text(
                    sub!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          ?aksi,
        ],
      ),
    );
  }
}

// Alias agar tidak bentrok dengan parameter bernama "judul".
TextStyle judul_(
  double size, {
  Color color = AppColors.text,
  FontWeight weight = FontWeight.w600,
}) => judul(size, color: color, weight: weight);

/// Scaffold standar: header + isi + tombol bawah opsional.
class Halaman extends StatelessWidget {
  final String judul;
  final String? sub;
  final bool kembali;
  final Widget? aksi;
  final Widget body;
  final Widget? bawah;
  final VoidCallback? onKembali;
  const Halaman({
    super.key,
    required this.judul,
    required this.body,
    this.sub,
    this.kembali = true,
    this.aksi,
    this.bawah,
    this.onKembali,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HeaderHalaman(
              judul: judul,
              sub: sub,
              kembali: kembali,
              aksi: aksi,
              onKembali: onKembali,
            ),
            Expanded(child: body),
            if (bawah != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: bawah,
              ),
          ],
        ),
      ),
    );
  }
}

class Kartu extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color warna;
  final Color garis;

  /// Bayangan halus (elevation rendah). Dimatikan otomatis untuk kartu
  /// berwarna (info/peringatan) agar tetap terlihat datar dan bersih.
  final bool bayangan;
  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.warna = Colors.white,
    this.garis = AppColors.border,
    this.bayangan = true,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    final pakaiBayangan = bayangan && warna == Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: pakaiBayangan ? bayanganHalus : null,
      ),
      child: Material(
        color: warna,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: pakaiBayangan ? const Color(0xFFEEF2F6) : garis,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class Lencana extends StatelessWidget {
  final String teks;
  final Color bg;
  final Color fg;
  const Lencana(
    this.teks, {
    super.key,
    this.bg = AppColors.soft,
    this.fg = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  /// (latar, teks) untuk tiap status antrean:
  /// terdaftar = biru lembut, dipanggil = amber mencolok, selesai = hijau.
  static (Color, Color) warna(String s) => switch (s) {
    StatusAntrean.terdaftar => (AppColors.terdaftarSoft, AppColors.terdaftar),
    StatusAntrean.dipanggil => (AppColors.dipanggilSoft, AppColors.dipanggil),
    StatusAntrean.dibatalkan => (AppColors.dangerSoft, AppColors.danger),
    _ => (AppColors.selesaiSoft, AppColors.selesai),
  };

  static IconData ikon(String s) => switch (s) {
    StatusAntrean.terdaftar => Icons.schedule_rounded,
    StatusAntrean.dipanggil => Icons.campaign_rounded,
    StatusAntrean.dibatalkan => Icons.cancel_outlined,
    _ => Icons.check_circle_rounded,
  };

  static String teks(String s) => switch (s) {
    StatusAntrean.terdaftar => 'Menunggu',
    StatusAntrean.dipanggil => 'Dipanggil',
    StatusAntrean.dibatalkan => 'Dibatalkan',
    _ => 'Selesai',
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = warna(status);
    final mencolok = status == StatusAntrean.dipanggil;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: mencolok
            ? Border.all(color: const Color(0xFFF59E0B), width: 1.2)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon(status), size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            teks(status),
            style: TextStyle(
              fontSize: 11,
              fontWeight: mencolok ? FontWeight.w800 : FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class KotakIkon extends StatelessWidget {
  final IconData ikon;
  final double ukuran;
  final Color bg;
  final Color fg;
  const KotakIkon(
    this.ikon, {
    super.key,
    this.ukuran = 44,
    this.bg = AppColors.soft,
    this.fg = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ukuran * 0.27),
      ),
      child: Icon(ikon, color: fg, size: ukuran * 0.5),
    );
  }
}

class AvatarDokter extends StatelessWidget {
  final String nama;
  final double ukuran;
  const AvatarDokter(this.nama, {super.key, this.ukuran = 52});

  @override
  Widget build(BuildContext context) {
    final bersih = nama.replaceAll(
      RegExp(r'^(dr|drg)\.?\s*', caseSensitive: false),
      '',
    );
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(ukuran * 0.25),
      ),
      alignment: Alignment.center,
      child: Text(
        bersih.isEmpty ? '?' : bersih[0].toUpperCase(),
        style: judul(ukuran * 0.4, color: AppColors.primary),
      ),
    );
  }
}

/// Tombol utama hijau dengan ikon di kanan dan status loading.
class TombolUtama extends StatelessWidget {
  final String label;
  final IconData? ikon;
  final VoidCallback? onPressed;
  final bool loading;
  const TombolUtama(
    this.label, {
    super.key,
    this.ikon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                ),
                if (ikon != null) ...[
                  const SizedBox(width: 8),
                  Icon(ikon, size: 20),
                ],
              ],
            ),
    );
  }
}

/// Tombol sekunder (hijau muda) atau bahaya (merah muda).
class TombolLembut extends StatelessWidget {
  final String label;
  final IconData? ikon;
  final VoidCallback? onPressed;
  final bool bahaya;
  final double tinggi;
  const TombolLembut(
    this.label, {
    super.key,
    this.ikon,
    this.onPressed,
    this.bahaya = false,
    this.tinggi = 48,
  });

  @override
  Widget build(BuildContext context) {
    final bg = bahaya ? AppColors.dangerSoft : AppColors.soft;
    final fg = bahaya ? AppColors.danger : AppColors.primary;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        minimumSize: Size.fromHeight(tinggi),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[Icon(ikon, size: 18), const SizedBox(width: 6)],
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
          ),
        ],
      ),
    );
  }
}

/// Label tebal di atas kolom isian, sesuai desain form.
class IsianBerlabel extends StatelessWidget {
  final String label;
  final Widget child;
  const IsianBerlabel(this.label, {super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class BarisInfo extends StatelessWidget {
  final String label;
  final String nilai;
  final TextStyle? gaya;
  const BarisInfo(this.label, this.nilai, {super.key, this.gaya});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              // Label panjang dibatasi agar nilai di kanan tidak terjepit.
              constraints: BoxConstraints(maxWidth: c.maxWidth * 0.55),
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                nilai.isEmpty ? '-' : nilai,
                textAlign: TextAlign.right,
                style:
                    gaya ??
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class JudulBagian extends StatelessWidget {
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  const JudulBagian(this.teks, {super.key, this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(teks, style: judul(17))),
          if (aksi != null)
            GestureDetector(
              onTap: onAksi,
              child: Text(
                aksi!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Status kosong (desain "Belum Ada Antrean / Riwayat").
class StatusKosong extends StatelessWidget {
  final String judul;
  final String pesan;
  final IconData ikon;
  const StatusKosong({
    super.key,
    required this.judul,
    required this.pesan,
    this.ikon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Kartu(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(ikon, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              Text(judul, textAlign: TextAlign.center, style: judul_(16)),
              const SizedBox(height: 6),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Memuat extends StatelessWidget {
  const Memuat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Kartu(
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.splash,
              ),
            ),
            SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Memuat Data Klinik...',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Mohon tunggu sebentar.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GagalMemuat extends StatelessWidget {
  final Object error;
  const GagalMemuat(this.error, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Kartu(
        warna: AppColors.dangerSoft,
        garis: const Color(0xFFFECACA),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.wifi_off, color: AppColors.danger),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gagal Memuat Data',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                  Text(
                    AuthService.pesanError(error),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KolomCari extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const KolomCari({super.key, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, color: AppColors.muted),
        isDense: true,
      ),
    );
  }
}

void tampilPesan(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? AppColors.danger : AppColors.text,
      ),
    );
}

Future<bool> konfirmasi(
  BuildContext context,
  String judulDialog,
  String isi, {
  String ya = 'Ya',
  bool bahaya = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(judulDialog, style: judul(18)),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal', style: TextStyle(color: AppColors.muted)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(90, 40),
            backgroundColor: bahaya ? AppColors.danger : AppColors.primary,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ya),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Validator form.
class Validasi {
  static String? wajib(String? v, String nama) =>
      (v == null || v.trim().isEmpty) ? '$nama wajib diisi' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v.trim());
    return ok ? null : 'Format email tidak valid';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  static String? noHp(String? v) {
    if (v == null || v.trim().isEmpty) return 'Nomor telepon wajib diisi';
    final ok = RegExp(r'^(\+62|62|0)8[0-9]{7,11}$')
        .hasMatch(v.trim().replaceAll('-', ''));
    return ok ? null : 'Nomor telepon tidak valid (contoh: 081234567890)';
  }

  static String? nik(String? v) {
    if (v == null || v.trim().isEmpty) return 'NIK wajib diisi';
    return RegExp(r'^\d{16}$').hasMatch(v.trim())
        ? null
        : 'NIK harus 16 digit angka';
  }
}

/// Bintang rating (tampilan atau pilihan bila [onPilih] diisi).
class BarisBintang extends StatelessWidget {
  final int nilai;
  final double ukuran;
  final ValueChanged<int>? onPilih;
  const BarisBintang(this.nilai, {super.key, this.ukuran = 18, this.onPilih});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onPilih == null ? null : () => onPilih!(i),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: onPilih == null ? 0 : 4,
              ),
              child: Icon(
                i <= nilai ? Icons.star_rounded : Icons.star_outline_rounded,
                size: ukuran,
                color: const Color(0xFFF59E0B),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lencana rating "★ 4.9 (142 Ulasan)".
class LencanaRating extends StatelessWidget {
  final double rata;
  final int jumlah;
  const LencanaRating(this.rata, this.jumlah, {super.key});

  @override
  Widget build(BuildContext context) => Lencana(
    jumlah == 0
        ? '★ Belum ada ulasan'
        : '★ ${rata.toStringAsFixed(1)} ($jumlah Ulasan)',
  );
}

/// Daftar menu dalam satu kartu (Profil, Menu Lainnya).
class KartuMenu extends StatelessWidget {
  final List<(String, IconData, VoidCallback)> menu;
  const KartuMenu(this.menu, {super.key});

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < menu.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 2,
              ),
              leading: KotakIkon(menu[i].$2, ukuran: 38),
              title: Text(
                menu[i].$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: menu[i].$3,
            ),
            if (i < menu.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

/// Dialog informasi dua tombol (desain overlay).
Future<bool> dialogAksi(
  BuildContext context, {
  required String judulDialog,
  required String isi,
  String tutup = 'Tutup',
  String? aksi,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judulDialog, style: judul(18)),
            const SizedBox(height: 10),
            Text(
              isi,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TombolLembut(
                    tutup,
                    onPressed: () => Navigator.pop(c, false),
                  ),
                ),
                if (aksi != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(aksi),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return r ?? false;
}

/// Kotak teks hijau muda berisi info singkat.
class KotakInfo extends StatelessWidget {
  final String teks;
  final bool bahaya;
  const KotakInfo(this.teks, {super.key, this.bahaya = false});

  @override
  Widget build(BuildContext context) {
    final fg = bahaya ? AppColors.danger : AppColors.primary;
    return Kartu(
      warna: bahaya ? AppColors.dangerSoft : AppColors.soft,
      garis: bahaya ? const Color(0xFFFECACA) : AppColors.softBorder,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            bahaya ? Icons.error_outline : Icons.info_outline,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: TextStyle(fontSize: 12, color: fg, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab bersegmen (Mendatang / Selesai / Dibatalkan).
class TabSegmen extends StatelessWidget {
  final List<String> label;
  final int pilih;
  final ValueChanged<int> onPilih;
  const TabSegmen({
    super.key,
    required this.label,
    required this.pilih,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (var i = 0; i < label.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onPilih(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == pilih ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: i == pilih ? Colors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dua tombol berdampingan Batal / Simpan pada form.
class TombolBatalSimpan extends StatelessWidget {
  final String simpan;
  final bool loading;
  final VoidCallback onSimpan;
  const TombolBatalSimpan({
    super.key,
    this.simpan = 'Simpan',
    required this.loading,
    required this.onSimpan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.text,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TombolUtama(simpan, loading: loading, onPressed: onSimpan),
        ),
      ],
    );
  }
}

/// Menjalankan aksi async dengan pesan sukses / gagal.
Future<bool> jalankan(
  BuildContext context,
  Future<void> Function() aksi, {
  String? sukses,
}) async {
  try {
    await aksi();
    if (context.mounted && sukses != null) tampilPesan(context, sukses);
    return true;
  } catch (e) {
    if (context.mounted) {
      tampilPesan(context, AuthService.pesanError(e), error: true);
    }
    return false;
  }
}

/// Header hijau di beranda pasien/dokter.
Widget kolomLabel(String label, String nilai) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 3),
      Text(
        nilai.isEmpty ? '-' : nilai,
        style: const TextStyle(fontSize: 14, height: 1.5),
      ),
    ],
  ),
);

/// StreamBuilder yang memasang ulang listener Firestore saat aplikasi kembali
/// aktif dan saat daftar ditarik ke bawah (pull to refresh), sehingga data
/// baru dari pengguna lain langsung terlihat tanpa login ulang.
class AliranSegar<T> extends StatefulWidget {
  final Stream<T> Function() sumber;
  final AsyncWidgetBuilder<T> builder;
  const AliranSegar({super.key, required this.sumber, required this.builder});

  @override
  State<AliranSegar<T>> createState() => _AliranSegarState<T>();
}

class _AliranSegarState<T> extends State<AliranSegar<T>>
    with WidgetsBindingObserver {
  late Stream<T> _stream = widget.sumber();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _segarkan();
  }

  Future<void> _segarkan() async {
    if (!mounted) return;
    setState(() => _stream = widget.sumber());
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _segarkan,
      child: StreamBuilder<T>(stream: _stream, builder: widget.builder),
    );
  }
}
