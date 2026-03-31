import 'package:flutter/material.dart';

// Pindahkan PortfolioItem ke sini agar bisa diakses
// oleh home_screen DAN portfolio_screen sekaligus
class PortfolioItem {
  final String title;
  final String description;
  final String category;
  final String tag;
  final Color color;
  final String? imagePath;

  const PortfolioItem({
    required this.title,
    required this.description,
    required this.category,
    required this.tag,
    required this.color,
    this.imagePath,
  });
}