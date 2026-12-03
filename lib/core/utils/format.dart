import 'package:intl/intl.dart';

// ---- Parsing aman ----
// mysql2 mengirim DECIMAL sebagai String dan BOOLEAN sebagai 0/1.

int toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? 0;
}

double toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? 0;
}

bool toBool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

String? toStr(dynamic v) {
  if (v == null) return null;
  final s = v.toString();
  return s.isEmpty ? null : s;
}

DateTime? toDate(dynamic v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString())?.toLocal();
}

// ---- Format tampilan ----

final NumberFormat _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String formatRupiah(num v) => _rupiah.format(v);

String formatDateTime(DateTime? d) =>
    d == null ? '-' : DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(d);

// ---- Status & metode ----

const List<String> orderStatuses = [
  'pending',
  'processing',
  'ready',
  'completed',
  'cancelled',
];

String orderStatusLabel(String s) {
  switch (s) {
    case 'pending':
      return 'Menunggu';
    case 'processing':
      return 'Diproses';
    case 'ready':
      return 'Siap diambil';
    case 'completed':
      return 'Selesai';
    case 'cancelled':
      return 'Dibatalkan';
    default:
      return s;
  }
}

String paymentMethodLabel(String m) => m == 'qris' ? 'QRIS' : 'Tunai';

String paymentStatusLabel(String s) => s == 'paid' ? 'Lunas' : 'Belum dibayar';

/// Mengembalikan MIME type bila ekstensi diizinkan backend (JPG/PNG/WebP).
String? imageMimeType(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return null;
}

// ---- Validator ----

String? validateRequired(String? v, String label) {
  if (v == null || v.trim().isEmpty) return '$label wajib diisi';
  return null;
}

String? validateEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Password wajib diisi';
  if (v.length < 8) return 'Password minimal 8 karakter';
  return null;
}
