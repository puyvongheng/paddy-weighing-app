import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_assets.dart';
import 'app_small_icon.dart';

/// Adaptive navigation container supporting bottom bar on mobile and rail on tablet.
class AdaptiveNavigationScaffold extends StatelessWidget {
  const AdaptiveNavigationScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isTablet = width >= 600;

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 48,
                  height: 48,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.grass,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
              ),
              selectedIconTheme: const IconThemeData(color: Colors.white),
              unselectedIconTheme: const IconThemeData(color: AppColors.textSecondary),
              indicatorColor: AppColors.primary,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('ទំព័រដើម'),
                ),
                NavigationRailDestination(
                  icon: SizedBox(
                    width: 24,
                    height: 24,
                    child: AppSmallIcon(
                      assetPath: AppAssets.scale,
                      size: 24,
                      fallbackIcon: Icons.scale_outlined,
                    ),
                  ),
                  selectedIcon: SizedBox(
                    width: 24,
                    height: 24,
                    child: AppSmallIcon(
                      assetPath: AppAssets.scale,
                      size: 24,
                      fallbackIcon: Icons.scale,
                    ),
                  ),
                  label: Text('ថ្លឹងស្រូវ'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: Text('ប្រវត្តិ'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('ការកំណត់'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    // Mobile Navigation Bar matching screenshot design
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF000000) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF1F1F23) : const Color(0xFFE4E4E7),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  label: 'ទំព័រដើម',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  selectedIndex: navigationShell.currentIndex,
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 1,
                  label: 'ថ្លឹងស្រូវ',
                  customIcon: const AppSmallIcon(
                    assetPath: AppAssets.scale,
                    size: 24,
                    fallbackIcon: Icons.scale_outlined,
                  ),
                  customActiveIcon: const AppSmallIcon(
                    assetPath: AppAssets.scale,
                    size: 24,
                    fallbackIcon: Icons.scale,
                  ),
                  selectedIndex: navigationShell.currentIndex,
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 2,
                  label: 'ប្រវត្តិ',
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long,
                  selectedIndex: navigationShell.currentIndex,
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 3,
                  label: 'ការកំណត់',
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  selectedIndex: navigationShell.currentIndex,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    IconData? icon,
    IconData? activeIcon,
    Widget? customIcon,
    Widget? customActiveIcon,
    required int selectedIndex,
    required bool isDark,
  }) {
    final isSelected = index == selectedIndex;
    final currentCustomIcon = isSelected ? (customActiveIcon ?? customIcon) : customIcon;

    return InkWell(
      onTap: () => _onDestinationSelected(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 16 : 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? const Color(0xFF15803D) : AppColors.primary)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: currentCustomIcon ??
                  Icon(
                    isSelected ? activeIcon : icon,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary),
                    size: 24,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? const Color(0xFF4ADE80) : AppColors.primary)
                    : (isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

