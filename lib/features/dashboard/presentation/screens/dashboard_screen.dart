import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_small_icon.dart';
import '../../../../app/theme/theme_mode_provider.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../../weighing/domain/weighing_providers.dart';
import '../../../weighing/domain/weighing_controller.dart';

/// Screen 1: Fast, Clean Monochrome & AMOLED Rice Weighing Dashboard Portal
/// Optimized for maximum performance, minimal battery consumption, and instantaneous load times.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final activeWeighing = ref.watch(weighingControllerProvider);
    final currencySettings = ref.watch(currencySettingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Clean Top Header Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 12.0),
                child: Row(
                  children: [
                    // App Logo
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: AppSmallIcon(
                          assetPath: AppAssets.scale,
                          size: 26,
                          fallbackIcon: Icons.scale,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Title & Subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'កត់ត្រាថ្លឹងស្រូវ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                              letterSpacing: 0.3,
                            ),
                          ),
                          Text(
                            'ប្រព័ន្ធកត់ត្រាទម្ងន់ស្រូវ & គិតប្រាក់រហ័ស',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? const Color(0xFFA1A1AA) : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Theme Toggle (Dark Mode / Light Mode)
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode_outlined,
                          color: isDark ? AppColors.brandGreen : AppColors.textPrimary,
                          size: 20,
                        ),
                        tooltip: isDark ? 'ប្តូរទៅរបៀបពន្លឺ (Light)' : 'ប្តូរទៅរបៀបងងឹត (AMOLED Pitch Black)',
                        onPressed: () {
                          ref.read(themeModeProvider.notifier).toggleTheme();
                        },
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Settings Button
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.settings_outlined,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                          size: 20,
                        ),
                        tooltip: 'ការកំណត់',
                        onPressed: () => context.go('/settings'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Active Draft Banner (ចំនួនដែលកំពុងបូក តែមិនទាន់បានបញ្ចប់)
            if (activeWeighing.bags.isNotEmpty && activeWeighing.status == SessionStatus.draft)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  child: InkWell(
                    onTap: () => context.go('/weighing'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1C1917) : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? const Color(0xFFF59E0B) : const Color(0xFFFBBF24),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.2 : 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_note, color: Color(0xFFD97706), size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        activeWeighing.customerName ?? 'អតិថិជនទូទៅ',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'កំពុងថ្លឹង (ពង្រាង)',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD97706)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${activeWeighing.bags.length} បាវ • ${activeWeighing.calculation.grossWeight.toStringAsFixed(1)} kg • ${currencySettings.formatKhrAmount(activeWeighing.calculation.finalAmount, customRate: activeWeighing.exchangeRateUsd)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD97706),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'បន្តថ្លឹង',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_ios, size: 10, color: Colors.white),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 3. Main Feature Navigation Cards (មុខងារចម្បង)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14.0, 6.0, 14.0, 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'មុខងារចម្បង',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF09090B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // Tile 1: Fast Weighing Keypad (Brand Green)
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'ថ្លឹងស្រូវរហ័ស',
                            subtitle: 'ផ្ទាំងចុចលេខ POS & តារាងបាវ',
                            icon: Icons.dialpad,
                            gradient: const [Color(0xFF15803D), Color(0xFF22C55E)],
                            isBrandGreen: true,
                            onTap: () => context.go('/weighing'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tile 2: History & Receipts
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'ប្រវត្តិថ្លឹងស្រូវ',
                            subtitle: 'បញ្ជីប្រតិបត្តិការ & វិក្កយបត្រ',
                            icon: Icons.receipt_long,
                            gradient: isDark
                                ? const [Color(0xFF18181B), Color(0xFF27272A)]
                                : const [Color(0xFF1E293B), Color(0xFF334155)],
                            isBrandGreen: false,
                            onTap: () => context.go('/history'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Tile 3: Customers Management
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'បញ្ជីអតិថិជន',
                            subtitle: 'គ្រប់គ្រងអ្នកលក់ស្រូវ & ប្រវត្តិ',
                            icon: Icons.people_outline,
                            gradient: isDark
                                ? const [Color(0xFF18181B), Color(0xFF27272A)]
                                : const [Color(0xFF334155), Color(0xFF475569)],
                            isBrandGreen: false,
                            onTap: () => context.push('/customers'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tile 4: Rice Types & Prices
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'ប្រភេទពូជស្រូវ',
                            subtitle: 'កំណត់តម្លៃក្នុង 1 kg & ពូជ',
                            icon: Icons.grass,
                            gradient: isDark
                                ? const [Color(0xFF18181B), Color(0xFF27272A)]
                                : const [Color(0xFF475569), Color(0xFF64748B)],
                            isBrandGreen: false,
                            onTap: () => context.push('/rice-types'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Tile 5: Backup & Cloud (koyframer/)
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'ការបម្រុងទុក',
                            subtitle: 'Folder koyframer & Cloud Phone',
                            icon: Icons.cloud_sync_outlined,
                            gradient: isDark
                                ? const [Color(0xFF18181B), Color(0xFF27272A)]
                                : const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                            isBrandGreen: false,
                            onTap: () => context.push('/backup'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tile 6: Settings
                        Expanded(
                          child: _buildActionTile(
                            context: context,
                            title: 'ការកំណត់',
                            subtitle: 'រូបិយប័ណ្ណ, អត្រាប្តូរ & Keypad',
                            icon: Icons.tune,
                            gradient: isDark
                                ? const [Color(0xFF18181B), Color(0xFF27272A)]
                                : const [Color(0xFF4338CA), Color(0xFF6366F1)],
                            isBrandGreen: false,
                            onTap: () => context.go('/settings'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required bool isBrandGreen,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(minHeight: 110),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: isDark && !isBrandGreen
                ? Border.all(color: AppColors.darkBorder, width: 1)
                : null,
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: isBrandGreen ? 0.35 : (isDark ? 0.25 : 0.18)),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isBrandGreen
                      ? Colors.white.withValues(alpha: 0.25)
                      : (isDark ? const Color(0xFF27272A) : Colors.white.withValues(alpha: 0.2)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: isBrandGreen
                      ? Colors.white
                      : (isDark ? AppColors.brandGreen : Colors.white),
                  size: 22,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
