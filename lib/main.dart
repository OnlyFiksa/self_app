import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';

// Import screens — pastikan file-file ini sudah ada di folder lib/screens/
import 'screens/home_screen.dart';
import 'screens/portfolio_screen.dart';
import 'screens/weight_screen.dart';
import 'screens/prayer_screen.dart';

// Import theme — pastikan file ini sudah ada di lib/theme/
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const SelfReminderApp());
}

class SelfReminderApp extends StatelessWidget {
  const SelfReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Self Reminder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // PENTING: Hapus keyword 'const' dari list ini
  // karena screen tidak semuanya const widget
  final List<Widget> _pages = const [
    HomeScreen(),
    PortfolioScreen(),
    WeightScreen(),
    PrayerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _GlassNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// -------------------------------------------------------
// GLASSMORPHISM BOTTOM NAV BAR
// -------------------------------------------------------
class _GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _GlassNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItemData> _items = [
    _NavItemData(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItemData(
      label: 'Portfolio',
      icon: Icons.folder_outlined,
      activeIcon: Icons.folder_rounded,
    ),
    _NavItemData(
      label: 'Weight',
      icon: Icons.monitor_weight_outlined,
      activeIcon: Icons.monitor_weight_rounded,
    ),
    _NavItemData(
      label: 'Prayer',
      icon: Icons.mosque_outlined,
      activeIcon: Icons.mosque_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: AppColors.navBg,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0x99FFFFFF),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F1C1C1A),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  _items.length,
                  (i) => _NavButton(
                    data: _items[i],
                    isActive: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.data,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xB3E8E7E4)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                isActive ? data.activeIcon : data.icon,
                key: ValueKey(isActive),
                size: 22,
                color: isActive
                    ? AppColors.textPrimary
                    : AppColors.textHint,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              data.label.toUpperCase(),
              style: TextStyle(
                fontSize: 7.5,
                letterSpacing: 0.8,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? AppColors.textPrimary
                    : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}