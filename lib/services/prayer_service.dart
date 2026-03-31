import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/prayer_model.dart';

// ============================================================
// SERVICE = semua logika komunikasi dengan API
// Screen tidak perlu tahu URL-nya apa, bagaimana parsing JSON,
// atau apa yang terjadi jika error. Itu semua urusan Service.
//
// Analogi: Service adalah "pegawai" yang pergi ke toko (API)
// dan membawakan barang (data) ke kamu (screen).
// Kamu tidak perlu tahu jalan ke tokonya.
// ============================================================
class PrayerService {
  // Base URL API — disimpan sebagai konstanta agar mudah diubah
  static const String _baseUrl = 'https://equran.id/api/shalat/kota';

  // ============================================================
  // PEMBELAJARAN: Static method
  // Pakai static karena PrayerService tidak perlu di-instantiate.
  // Cukup panggil: PrayerService.fetchPrayerTimes(...)
  // Tanpa perlu: final service = PrayerService(); service.fetch()
  // ============================================================
  static Future<List<PrayerModel>> fetchPrayerTimes({
    required int cityId,
  }) async {
    final now = DateTime.now();

    // Bangun URL lengkap dengan parameter tanggal hari ini
    final uri = Uri.parse('$_baseUrl/$cityId/${now.day}/${now.month}/${now.year}');

    // Kirim HTTP GET, tunggu max 10 detik
    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    // Jika server tidak merespons dengan sukses, lempar exception
    // Screen yang memanggil akan menangkapnya di try-catch
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat jadwal shalat (${response.statusCode})');
    }

    // Parse JSON: String → Map<String, dynamic>
    final Map<String, dynamic> json = jsonDecode(response.body);

    // Ambil bagian 'data' dari response equran.id
    // Jika tidak ada key 'data', gunakan root JSON langsung
    final data = (json['data'] as Map<String, dynamic>?) ?? json;

    // ============================================================
    // PEMBELAJARAN: Buat list model dari data API
    // Setiap waktu shalat dibuat menggunakan PrayerModel.fromMap()
    // yang sudah kita definisikan di prayer_model.dart.
    // 'keys' berisi beberapa kemungkinan nama field di JSON
    // karena equran.id kadang tidak konsisten (Subuh vs subuh).
    // ============================================================
    return [
      PrayerModel.fromMap(
        data: data,
        keys: ['Subuh', 'subuh', 'fajr'],
        id:   'Subuh',
        en:   'Fajr',
        icon: Icons.bedtime_outlined,
      ),
      PrayerModel.fromMap(
        data: data,
        keys: ['Dzuhur', 'dzuhur', 'Dhuhr', 'dhuhr'],
        id:   'Dzuhur',
        en:   'Dhuhr',
        icon: Icons.wb_sunny_outlined,
      ),
      PrayerModel.fromMap(
        data: data,
        keys: ['Ashar', 'ashar', 'Asr', 'asr'],
        id:   'Ashar',
        en:   'Asr',
        icon: Icons.light_mode_outlined,
      ),
      PrayerModel.fromMap(
        data: data,
        keys: ['Maghrib', 'maghrib'],
        id:   'Maghrib',
        en:   'Maghrib',
        icon: Icons.wb_twilight_outlined,
      ),
      PrayerModel.fromMap(
        data: data,
        keys: ["Isya'", 'Isya', 'isya', 'isha'],
        id:   "Isya'",
        en:   'Isha',
        icon: Icons.nights_stay_outlined,
      ),
    ];
  }

  // ============================================================
  // Data fallback — dipakai oleh screen jika fetchPrayerTimes
  // melempar exception (tidak ada internet, timeout, dll).
  // Diletakkan di Service karena ini bagian dari "sumber data".
  // ============================================================
  static List<PrayerModel> getFallbackData() {
    return [
      const PrayerModel(id: 'Subuh',   en: 'Fajr',    time: '04:20', icon: Icons.bedtime_outlined),
      const PrayerModel(id: 'Dzuhur',  en: 'Dhuhr',   time: '11:45', icon: Icons.wb_sunny_outlined),
      const PrayerModel(id: 'Ashar',   en: 'Asr',     time: '15:10', icon: Icons.light_mode_outlined),
      const PrayerModel(id: 'Maghrib', en: 'Maghrib', time: '17:55', icon: Icons.wb_twilight_outlined),
      const PrayerModel(id: "Isya'",   en: 'Isha',    time: '19:10', icon: Icons.nights_stay_outlined),
    ];
  }
}