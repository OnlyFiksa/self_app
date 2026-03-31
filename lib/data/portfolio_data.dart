import 'package:flutter/material.dart';
import '../models/portfolio_model.dart';

// ============================================================
// PEMBELAJARAN: Centralized Data / Single Source of Truth
//
// Daripada list _items ditulis ulang di home_screen DAN
// portfolio_screen (duplikasi = rawan tidak sinkron),
// kita simpan SATU SAJA di sini.
//
// Kedua screen tinggal import file ini.
// Jika mau tambah/ubah portfolio → edit di satu tempat saja.
// ============================================================
class PortfolioData {
  // private constructor — class ini tidak perlu di-instantiate
  PortfolioData._();

  static const List<PortfolioItem> items = [
    PortfolioItem(
      title: 'Self Reminder App',
      description: 'Aplikasi mobile personal dashboard menggunakan Flutter dengan integrasi API jadwal shalat.',
      category: 'Mobile',
      tag: 'Flutter · Dart',
      color: Color(0xFFECEBE8),
      imagePath: 'assets/images/self_app.png',
    ),
    PortfolioItem(
      title: 'UI Kit Minimalis',
      description: 'Desain sistem komponen UI dengan pendekatan minimalis dan typography-first.',
      category: 'UI/UX',
      tag: 'Figma · Design System',
      color: Color(0xFFE8EAE6),
      imagePath: 'assets/images/UiKit.png',
    ),
    PortfolioItem(
      title: 'Landing Page Brand',
      description: 'Website landing page untuk brand lokal dengan animasi scroll dan desain responsif.',
      category: 'Web',
      tag: 'HTML · CSS · JS',
      color: Color(0xFFEBE8EA),
      imagePath: 'assets/images/LandingPage.png',
    ),
    PortfolioItem(
      title: 'Studi Kasus Tipografi',
      description: 'Eksplorasi tipografi sebagai elemen utama visual dalam media cetak dan digital.',
      category: 'Lainnya',
      tag: 'Research · Editorial',
      color: Color(0xFFE8EBEA),
      imagePath: 'assets/images/Tipografi.png',
    ),
  ];

  // Helper: ambil 3 item pertama untuk preview di home screen
  static List<PortfolioItem> get previewItems => items.take(3).toList();
}