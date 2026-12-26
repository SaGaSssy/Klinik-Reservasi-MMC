import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Nama klinik yang tampil di aplikasi. Desain Figma memakai "Klinik MMC";
/// ubah di sini bila perlu.
const namaKlinik = 'Klinik MMC';

/// Kepanjangan MMC.
const namaLengkapKlinik = 'Muhammadiyah Medical Center';

/// Palet medis bernuansa teal (Material 3). Semua layar memakai warna dari
/// sini, jadi cukup ubah kelas ini untuk mengganti tema seluruh aplikasi.
class AppColors {
  static const primary = Color(0xFF0D9488); // teal medis: tombol, header
  static const primaryDark = Color(0xFF0F766E); // gradasi header
  static const splash = Color(0xFF14B8A6); // latar splash, aksen
  static const soft = Color(0xFFCCFBF1); // tombol sekunder, chip
  static const softBorder = Color(0xFF99F6E4);
  static const card = Color(0xFFFFFFFF);
  // Warna status antrean.
  static const terdaftar = Color(0xFF2563EB); // biru lembut
  static const terdaftarSoft = Color(0xFFEFF6FF);
  static const dipanggil = Color(0xFFB45309); // amber mencolok
  static const dipanggilSoft = Color(0xFFFEF3C7);
  static const selesai = Color(0xFF15803D); // hijau lembut
  static const selesaiSoft = Color(0xFFDCFCE7);
  static const background = Color(0xFFF8FAFC);
  static const border = Color(0xFFE2E8F0);
  static const text = Color(0xFF1E293B);
  static const muted = Color(0xFF64748B);
  static const danger = Color(0xFF991B1B);
  static const dangerSoft = Color(0xFFFEECEC);
  static const warning = Color(0xFF92400E);
  static const warningSoft = Color(0xFFFEF3C7);
  static const info = Color(0xFF1D4ED8);
  static const infoSoft = Color(0xFFDBEAFE);
}

/// Font judul (perkiraan dari desain: Lexend), isi (Inter), kode (JetBrains Mono).
TextStyle judul(
  double size, {
  Color color = AppColors.text,
  FontWeight weight = FontWeight.w600,
}) => GoogleFonts.lexend(fontSize: size, fontWeight: weight, color: color);

/// Bayangan halus untuk kartu (elevation rendah).
const bayanganHalus = [
  BoxShadow(color: Color(0x0F0F172A), blurRadius: 12, offset: Offset(0, 4)),
  BoxShadow(color: Color(0x080F172A), blurRadius: 2, offset: Offset(0, 1)),
];

TextStyle mono(
  double size, {
  Color color = AppColors.primary,
  FontWeight weight = FontWeight.w700,
}) =>
    GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: weight, color: color);

ThemeData buildTheme() {
  const radius = BorderRadius.all(Radius.circular(12));
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: Colors.white,
      secondary: AppColors.splash,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: judul(20),
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Color(0x330F172A),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.background,
      selectedColor: AppColors.soft,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
      labelStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    ),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.primary),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      prefixIconColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.focused)
            ? AppColors.primary
            : AppColors.muted,
      ),
      suffixIconColor: AppColors.muted,
      labelStyle: const TextStyle(color: AppColors.muted),
      floatingLabelStyle: const TextStyle(color: AppColors.primary),
      errorBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.danger, width: 1.5),
      ),
      border: const OutlineInputBorder(borderRadius: radius),
      enabledBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        minimumSize: const Size.fromHeight(50),
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.soft,
      indicatorShape: const StadiumBorder(),
      elevation: 3,
      shadowColor: const Color(0x220F172A),
      surfaceTintColor: Colors.white,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => GoogleFonts.inter(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 22,
          color: s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.muted,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  );
}
