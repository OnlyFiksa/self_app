import 'package:flutter/material.dart';
import 'dart:math';
import '../../theme/app_theme.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();

  double? _bmi;
  String? _category;
  double? _idealWeight;
  bool _showResult = false;

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final double? h = double.tryParse(_heightCtrl.text);
    final double? w = double.tryParse(_weightCtrl.text);

    if (h == null || w == null || h < 50 || h > 280 || w < 10 || w > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Masukkan nilai yang valid', style: TextStyle(color: Colors.white)),
          backgroundColor: AppColors.accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        ),
      );
      return;
    }

    final double hm  = h / 100;
    final double bmi = w / pow(hm, 2);
    final double ideal = 22.0 * pow(hm, 2);

    String category;
    if (bmi < 18.5) {
  category = 'Underweight';
} else if (bmi < 25.0) {
  category = 'Normal';
} else if (bmi < 30.0) {
  category = 'Overweight';
} else {
  category = 'Obesitas';
}

    setState(() { _bmi = bmi; _category = category; _idealWeight = ideal; _showResult = true; });
    FocusScope.of(context).unfocus();
  }

  Color get _categoryColor {
    switch (_category) {
      case 'Underweight': return const Color(0xFF5B8DB8);
      case 'Normal':      return const Color(0xFF4A8C6E);
      case 'Overweight':  return const Color(0xFFB8864E);
      case 'Obesitas':    return const Color(0xFFB85B5B);
      default:            return AppColors.accentLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background,
            title: Text('Self Reminder', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.3)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('KESEHATAN', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  Text('Kalkulasi\nBerat Badan', style: AppTextStyles.heading1),
                  const SizedBox(height: 8),
                  const Text('Hitung BMI dan berat ideal kamu secara akurat.', style: AppTextStyles.caption),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(child: _InputCard(label: 'Tinggi Badan', icon: Icons.height_rounded,          controller: _heightCtrl, hint: '170', unit: 'cm')),
                      const SizedBox(width: 12),
                      Expanded(child: _InputCard(label: 'Berat Badan',  icon: Icons.monitor_weight_outlined, controller: _weightCtrl, hint: '65',  unit: 'kg')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Hitung Sekarang', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                          SizedBox(width: 8),
                          Icon(Icons.calculate_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildResultCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x80E8E7E4), width: 1),
        boxShadow: const [BoxShadow(color: Color(0x0A1C1C1A), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: AppColors.surfaceMid, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.analytics_outlined, size: 20, color: AppColors.accentLight),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hasil Analisis', style: AppTextStyles.heading3.copyWith(fontSize: 15)),
                  Text(
                    _showResult ? 'Berdasarkan data kamu' : 'Masukkan data untuk melihat hasil',
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedOpacity(
            opacity: _showResult ? 1.0 : 0.25,
            duration: const Duration(milliseconds: 400),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _MetricBox(value: _showResult ? _bmi!.toStringAsFixed(1) : '—', label: 'BMI', highlight: false)),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: _MetricBox(value: _showResult ? _category! : '—', label: 'Kategori', highlight: _showResult, highlightColor: _categoryColor)),
                    const SizedBox(width: 8),
                    Expanded(child: _MetricBox(value: _showResult ? '${_idealWeight!.toStringAsFixed(1)}kg' : '—', label: 'Ideal', highlight: false)),
                  ],
                ),
                if (_showResult) ...[
                  const SizedBox(height: 18),
                  _buildBmiBar(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBmiBar() {
    final double clamped  = _bmi!.clamp(10.0, 40.0);
    final double progress = (clamped - 10.0) / 30.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SKALA BMI', style: AppTextStyles.label.copyWith(fontSize: 8)),
        const SizedBox(height: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 8,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF5B8DB8), Color(0xFF4A8C6E), Color(0xFFB8864E), Color(0xFFB85B5B)]),
                ),
              ),
            ),
            Positioned(
              left: 0, right: 0, top: -4,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final double left = (constraints.maxWidth * progress).clamp(6.0, constraints.maxWidth - 6.0);
                  return Stack(children: [
                    Positioned(
                      left: left - 8,
                      child: Container(
                        width: 16, height: 16,
                        decoration: BoxDecoration(
                          color: _categoryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [BoxShadow(color: Color.fromARGB(90, _categoryColor.r.toInt(), _categoryColor.g.toInt(), _categoryColor.b.toInt()), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                      ),
                    ),
                  ]);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['< 18.5','18.5–25','25–30','> 30'].map((t) =>
            Text(t, style: AppTextStyles.label.copyWith(fontSize: 7.5, letterSpacing: 0.3))).toList(),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['Kurus','Normal','Gemuk','Obese'].map((t) =>
            Text(t, style: AppTextStyles.caption.copyWith(fontSize: 9))).toList(),
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;
  final Color? highlightColor;
  const _MetricBox({required this.value, required this.label, required this.highlight, this.highlightColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: highlight && highlightColor != null
            ? Color.fromARGB(20, highlightColor!.r.toInt(), highlightColor!.g.toInt(), highlightColor!.b.toInt())
            : AppColors.surfaceMid,
        borderRadius: BorderRadius.circular(12),
        border: highlight && highlightColor != null
            ? Border.all(color: Color.fromARGB(50, highlightColor!.r.toInt(), highlightColor!.g.toInt(), highlightColor!.b.toInt()), width: 1)
            : null,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: value.length > 7 ? 12 : 18,
              fontWeight: FontWeight.w700,
              color: highlight && highlightColor != null ? highlightColor : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(label.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 7.5), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final String unit;
  const _InputCard({required this.label, required this.icon, required this.controller, required this.hint, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x80E8E7E4), width: 1),
        boxShadow: const [BoxShadow(color: Color(0x0A1C1C1A), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 8)),
              Icon(icon, size: 15, color: AppColors.textHint),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0x80AAAAA8)),
              filled: true,
              fillColor: AppColors.surfaceMid,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 6),
          Text(unit.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 8)),
        ],
      ),
    );
  }
}