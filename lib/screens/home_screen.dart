import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/portfolio_data.dart';    // ← import data

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileSection(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('NAVIGASI'),
                  const SizedBox(height: 12),
                  _buildPortfolioCard(),
                  const SizedBox(height: 12),
                  _buildSmallCardRow(),
                  const SizedBox(height: 28),
                  _buildSectionLabel('RINGKASAN'),
                  const SizedBox(height: 12),
                  _buildSummaryCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text(
        'Self Reminder',
        style: TextStyle(
          fontSize: 19, fontWeight: FontWeight.w800,
          color: AppColors.textPrimary, letterSpacing: -0.3,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _CircleIconButton(
            icon: Icons.notifications_none_rounded,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceDark,
                  border: Border.all(color: AppColors.surface, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x141C1C1A),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/profile.jpeg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person_rounded,
                        size: 46,
                        color: AppColors.textHint,
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 2, right: 2,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(color: Color(0x0F000000), blurRadius: 6),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'Taufik Darmawan',
            style: TextStyle(
              fontSize: 26, fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -1.0, height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 5),
        const Center(
          child: Text('FULL STACK DEVELOPER', style: AppTextStyles.label),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceDark, width: 1),
            ),
            child: const Text(
              '"Jadikan masa depan sebagai tujuan dan jadikan masa lalu sebagai pembelajaran"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11, fontStyle: FontStyle.italic,
                color: AppColors.textSecondary, height: 1.7,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String text) => Text(text, style: AppTextStyles.label);

  Widget _buildPortfolioCard() {
    // Ambil 3 item pertama dari data terpusat
    final previews = PortfolioData.previewItems;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('KARYA TERPILIH', style: AppTextStyles.label),
                  const SizedBox(height: 4),
                  Text('Portfolio', style: AppTextStyles.heading2),
                ],
              ),
              Container(
                width: 36, height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceMid,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.accentLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ============================================================
          // Thumbnail dari data portfolio yang sesungguhnya
          // ============================================================
          Row(
            children: List.generate(previews.length, (i) {
              final item = previews[i];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < previews.length - 1 ? 8 : 0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: item.imagePath != null
                          // Ada gambar → tampilkan gambar asli
                          ? Image.asset(
                              item.imagePath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                // Gambar error → fallback ke warna
                                return Container(color: item.color);
                              },
                            )
                          // Tidak ada gambar → fallback ke warna
                          : Container(color: item.color),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallCardRow() {
    return Row(
      children: [
        Expanded(
          child: _SmallNavCard(
            icon: Icons.monitor_weight_outlined,
            title: 'Weight',
            subtitle: 'Track BMI',
            onTap: () {},
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SmallNavCard(
            icon: Icons.mosque_outlined,
            title: 'Prayer',
            subtitle: 'Jadwal Shalat',
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.surfaceMid,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              color: AppColors.accentLight,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fokus Mingguan',
                  style: AppTextStyles.heading3.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                const Text('4 dari 7 tugas selesai', style: AppTextStyles.caption),
              ],
            ),
          ),
          Text('57%', style: AppTextStyles.heading2.copyWith(fontSize: 19)),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: const Color(0x80E8E7E4), width: 1),
    boxShadow: const [
      BoxShadow(color: Color(0x0A1C1C1A), blurRadius: 20, offset: Offset(0, 6)),
    ],
  );
}

class _SmallNavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SmallNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x80E8E7E4), width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x0A1C1C1A), blurRadius: 20, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: AppColors.surfaceMid,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.accentLight),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.heading3.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  subtitle.toUpperCase(),
                  style: AppTextStyles.label.copyWith(fontSize: 8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: const BoxDecoration(
          color: AppColors.surfaceMid,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: AppColors.accentLight),
      ),
    );
  }
}