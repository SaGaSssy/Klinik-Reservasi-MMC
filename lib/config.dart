/// Pengaturan yang perlu diisi sendiri. Lihat README bagian "Kode OTP email".
class Konfig {
  /// Pengiriman kode OTP lewat EmailJS (https://www.emailjs.com, paket gratis).
  /// Gmail yang terhubung ke EmailJS hanya menjadi PENGIRIM; penerimanya
  /// adalah email pasien (parameter template `to_email`). Di template EmailJS,
  /// kolom "To Email" wajib diisi {{to_email}}.
  static const emailjsServiceId = 'service_c1z93lo';
  static const emailjsTemplateId = 'template_xr16s3c';
  static const emailjsPublicKey = 'KTVFMxIUHXL7mCIMV';

  /// Opsional: "Private Key" EmailJS bila mode Strict diaktifkan.
  static const emailjsPrivateKey = '';

  static bool get otpLewatEmail =>
      emailjsServiceId.isNotEmpty &&
      emailjsTemplateId.isNotEmpty &&
      emailjsPublicKey.isNotEmpty;

  /// Masa berlaku kode OTP.
  static const masaBerlakuOtp = Duration(minutes: 5);

  /// Jeda sebelum boleh kirim ulang OTP.
  static const jedaKirimUlang = Duration(seconds: 60);
}
