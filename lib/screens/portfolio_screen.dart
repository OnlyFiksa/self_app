import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/portfolio_data.dart';    // ← import data terpusat
import '../models/portfolio_model.dart'; // ← import model


class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'UI/UX', 'Mobile', 'Web', 'Lainnya'];


  List<PortfolioItem> get _filteredItems {
    if (_selectedFilter == 'Semua') return PortfolioData.items;
    return PortfolioData.items
        .where((e) => e.category == _selectedFilter)
        .toList();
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
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('KARYA SAYA', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  Text('Portfolio\nRetrospektif.', style: AppTextStyles.heading1),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final isActive = _filters[i] == _selectedFilter;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = _filters[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.accent : AppColors.surfaceMid,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              _filters[i],
                              style: TextStyle(
                                fontSize: 11,
                                color: isActive ? Colors.white : AppColors.textSecondary,
                                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 120),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _PortfolioCard(item: _filteredItems[i]),
                ),
                childCount: _filteredItems.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  final PortfolioItem item;
  const _PortfolioCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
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
        children: [

          // ============================================
          // Area gambar portfolio
          // ============================================
          ClipRRect(
            // Hanya pojok atas yang rounded, mengikuti card
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: item.imagePath != null
                // Jika imagePath ada → tampilkan gambar asli
                ? Image.asset(
                    item.imagePath!,   // ! artinya kita yakin tidak null
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // Jika file gambar tidak ditemukan → fallback ke placeholder
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder();
                    },
                  )
                // Jika imagePath null → tampilkan placeholder warna
                : _buildPlaceholder(),
          ),

          // Info teks (tidak berubah)
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(item.title, style: AppTextStyles.heading3)),
                    const SizedBox(width: 12),
                    const Icon(Icons.north_east_rounded, size: 16, color: AppColors.textHint),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.description, style: AppTextStyles.caption),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMid,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.tag.toUpperCase(),
                    style: AppTextStyles.label.copyWith(fontSize: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Placeholder saat gambar belum ada atau gagal dimuat
  Widget _buildPlaceholder() {
    return Container(
      height: 150,
      width: double.infinity,
      color: item.color,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 36,
          color: AppColors.textHint.withAlpha(100),
        ),
      ),
    );
  }
}