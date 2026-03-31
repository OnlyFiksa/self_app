import 'package:flutter/material.dart';

// ============================================================
// MODEL = representasi data dari API
// Tugasnya HANYA menyimpan data, tidak ada logika HTTP di sini.
//
// Mirip seperti "cetakan" — setiap waktu shalat dari API
// akan dibentuk menjadi object PrayerModel ini.
// ============================================================
class PrayerModel {
  final String id;       // nama Indonesia: Subuh, Dzuhur, dst
  final String en;       // nama Inggris: Fajr, Dhuhr, dst
  final String time;     // waktu: "04:20"
  final IconData icon;   // icon untuk ditampilkan di UI

  // const constructor → object bisa dibuat sebagai konstanta
  const PrayerModel({
    required this.id,
    required this.en,
    required this.time,
    required this.icon,
  });

  // ============================================================
  // PEMBELAJARAN: Factory Constructor
  // Digunakan untuk membuat object dari Map (hasil jsonDecode).
  // Kenapa factory? Karena proses pembuatannya butuh logika
  // (parsing string, fallback key, dll) — bukan sekadar assign.
  //
  // Pola ini sangat umum di Flutter untuk parsing JSON API.
  // ============================================================
  factory PrayerModel.fromMap({
    required Map<String, dynamic> data,
    required List<String> keys,   // kemungkinan nama key di JSON
    required String id,
    required String en,
    required IconData icon,
  }) {
    return PrayerModel(
      id:   id,
      en:   en,
      icon: icon,
      time: _parseTime(data, keys),
    );
  }

  // Helper private — ambil waktu dari Map dengan beberapa
  // kemungkinan key nama (API kadang tidak konsisten)
  static String _parseTime(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      if (data[key] != null) {
        final raw   = data[key].toString();
        final parts = raw.split(':');
        if (parts.length >= 2) {
          // Ambil hanya HH:mm, buang detik jika format HH:mm:ss
          return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
        }
        return raw;
      }
    }
    return '--:--'; // default jika key tidak ditemukan di JSON
  }

  // ============================================================
  // PEMBELAJARAN: copyWith pattern
  // Berguna jika ingin membuat object baru dengan beberapa
  // field yang diubah, tanpa harus tulis ulang semua field.
  // Contoh: model.copyWith(time: '05:00')
  // ============================================================
  PrayerModel copyWith({
    String? id,
    String? en,
    String? time,
    IconData? icon,
  }) {
    return PrayerModel(
      id:   id   ?? this.id,
      en:   en   ?? this.en,
      time: time ?? this.time,
      icon: icon ?? this.icon,
    );
  }

  // toString berguna untuk debugging — print(model) jadi readable
  @override
  String toString() => 'PrayerModel(id: $id, time: $time)';
}