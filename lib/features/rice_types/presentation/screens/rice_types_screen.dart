import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/rice_type_model.dart';
import '../../domain/rice_type_providers.dart';

/// Rice types management screen with price settings and toggle activation.
class RiceTypesScreen extends ConsumerStatefulWidget {
  const RiceTypesScreen({super.key});

  @override
  ConsumerState<RiceTypesScreen> createState() => _RiceTypesScreenState();
}

class _RiceTypesScreenState extends ConsumerState<RiceTypesScreen> {
  Future<void> _showRiceTypeDialog([RiceTypeModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? '${existing.defaultPricePerKg}' : '${AppConstants.defaultRicePriceKhr}',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'បន្ថែមប្រភេទស្រូវថ្មី' : 'កែប្រែប្រភេទស្រូវ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'ឈ្មោះពូជស្រូវ *',
                  hintText: 'ឧ. ស្រូវសែនក្រអូប',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'តម្លៃលំនាំដើមក្នុង 1 kg (៛) *',
                  suffixText: '៛',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'ការពិពណ៌នា',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty && int.tryParse(priceCtrl.text.trim()) != null) {
                Navigator.of(ctx).pop(true);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('រក្សាទុក'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final repo = ref.read(riceTypeRepositoryProvider);
      final price = int.parse(priceCtrl.text.trim());
      if (existing == null) {
        await repo.insert(
          name: nameCtrl.text.trim(),
          defaultPricePerKg: price,
          description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
        );
      } else {
        await repo.update(
          existing.copyWith(
            name: nameCtrl.text.trim(),
            defaultPricePerKg: price,
            description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final typesAsync = ref.watch(allRiceTypesStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('ប្រភេទស្រូវ', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRiceTypeDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែមប្រភេទស្រូវ'),
      ),
      body: typesAsync.when(
        data: (types) {
          if (types.isEmpty) {
            return const EmptyState(
              title: 'មិនមានប្រភេទស្រូវទេ',
              description: 'ចុចប៊ូតុង "បន្ថែមប្រភេទស្រូវ" ដើម្បីបង្កើត',
              icon: Icons.grass,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: types.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final type = types[index];
              return Card(
                margin: EdgeInsets.zero,
                color: isDark ? AppColors.darkSurface : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                  side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.grass, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'តម្លៃ: ${CurrencyFormatter.formatKhr(type.defaultPricePerKg)} / kg',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.brandGreen : AppColors.secondaryDark,
                              ),
                            ),
                            if (type.description != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                type.description!,
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                        onPressed: () => _showRiceTypeDialog(type),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(
                            context: context,
                            title: 'លុបប្រភេទស្រូវ',
                            message: 'តើអ្នកចង់លុប "${type.name}" មែនទេ?',
                            confirmText: 'លុប',
                            isDanger: true,
                          );
                          if (confirm) {
                            await ref.read(riceTypeRepositoryProvider).delete(type.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('កំហុស: $e')),
      ),
    );
  }
}

