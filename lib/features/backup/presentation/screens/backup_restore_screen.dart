import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../settings/domain/feedback_settings_provider.dart';
import '../../data/koyframer_storage_service.dart';

/// Modern, responsive, dark-mode-ready screen for backing up data in `koyframer`
/// and syncing/sharing to Cloud Phone (Google Drive, Telegram, Cloud storage).
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _isLoading = false;
  String _rootPath = 'កំពុងពិនិត្យ...';
  Map<String, int> _stats = {'backups': 0, 'receipts': 0, 'reports': 0, 'land': 0};
  List<File> _backups = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final rootDir = await KoyframerStorageService.getKoyframerRoot();
      final stats = await KoyframerStorageService.getStats();
      final backups = await KoyframerStorageService.listBackups();

      if (mounted) {
        setState(() {
          _rootPath = rootDir.path;
          _stats = stats;
          _backups = backups;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleBackupNow() async {
    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      final result = await KoyframerStorageService.createBackup(db);
      await _loadData();

      if (!mounted) return;
      ref.read(feedbackSettingsProvider.notifier).playSuccess();
      final isDark = Theme.of(context).brightness == Brightness.dark;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.brandGreen, size: 26),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'បម្រុងទុកជោគជ័យ!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ទិន្នន័យត្រូវបានរក្សាទុកក្នុង Folder «koyframer» រួចរាល់៖',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📁 ${p.basename(result.jsonFile.path)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '📁 ${p.basename(result.dbFile.path)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const Divider(height: 14),
                    Text(
                      '• សរុបប្រតិបត្តិការ: ${result.sessionCount} លើក\n• សរុបបាវ: ${result.totalBags} បាវ\n• អតិថិជន: ${result.customerCount} នាក់',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF166534),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('បិទ'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                minimumSize: const Size(120, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.cloud_upload_outlined, size: 18),
              label: const Text('បញ្ជូនទៅ Cloud'),
              onPressed: () {
                Navigator.of(ctx).pop();
                KoyframerStorageService.shareFile(result.jsonFile);
              },
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('បរាជ័យក្នុងការបម្រុងទុក: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleRestore(File file) async {
    final fileName = p.basename(file.path);
    final confirm = await ConfirmDialog.show(
      context: context,
      title: 'ស្ដារទិន្នន័យ (Restore)',
      message:
          'តើអ្នកប្រាកដជាចង់ស្ដារទិន្នន័យពីឯកសារ «$fileName» នេះមែនទេ? ទិន្នន័យបច្ចុប្បន្ននឹងត្រូវបានជំនួសដោយទិន្នន័យបម្រុងទុកនេះ។',
      confirmText: 'ស្ដារទិន្នន័យ',
      isDanger: true,
    );

    if (!confirm || !mounted) return;

    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      final success = await KoyframerStorageService.restoreFromBackup(file, db);
      await _loadData();

      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ ស្ដារទិន្នន័យពី Folder koyframer ជោគជ័យ!'),
            backgroundColor: AppColors.primary,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ បរាជ័យក្នុងការស្ដារទិន្នន័យ សូមពិនិត្យឯកសារឡើងវិញ'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('កំហុសពេលស្ដារទិន្នន័យ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleDeleteBackup(File file) async {
    final fileName = p.basename(file.path);
    final confirm = await ConfirmDialog.show(
      context: context,
      title: 'លុបឯកសារបម្រុងទុក',
      message: 'តើអ្នកចង់លុបឯកសារ «$fileName» ពី Folder koyframer ឬទេ?',
      confirmText: 'លុប',
      isDanger: true,
    );

    if (confirm && mounted) {
      try {
        await file.delete();
        await _loadData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('មិនអាចលុបឯកសារ: $e'), backgroundColor: AppColors.error),
          );
        }
      }
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'ការបម្រុងទុក & Cloud',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFF15803D),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
            tooltip: 'ផ្ទុកទិន្នន័យឡើងវិញ',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 720;

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              _buildHeroFolderCard(isDark),
                              const SizedBox(height: 14),
                              _buildPrimaryActionRow(isDark),
                              const SizedBox(height: 16),
                              _buildCloudGuideCard(isDark),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 6,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                            children: [
                              _buildBackupsSectionHeader(isDark),
                              const SizedBox(height: 10),
                              _buildBackupsList(isDark),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(14.0),
                    children: [
                      _buildHeroFolderCard(isDark),
                      const SizedBox(height: 14),
                      _buildPrimaryActionRow(isDark),
                      const SizedBox(height: 20),
                      _buildBackupsSectionHeader(isDark),
                      const SizedBox(height: 10),
                      _buildBackupsList(isDark),
                      const SizedBox(height: 18),
                      _buildCloudGuideCard(isDark),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
    );
  }

  Widget _buildHeroFolderCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF064E3B), const Color(0xFF0F172A)]
              : [const Color(0xFF15803D), const Color(0xFF0D9488)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF15803D).withValues(alpha: isDark ? 0.25 : 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.folder_special_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ថតឯកសារទិន្នន័យ (koyframer)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'សម្រាប់ Backup & រក្សាទុកលើ Cloud Phone',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _rootPath,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _rootPath));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បានចម្លងផ្លូវ Folder koyframer រួចរាល់!'),
                        duration: Duration(milliseconds: 1000),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(Icons.copy_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildHeroStat(Icons.save_outlined, 'Backups', _stats['backups'] ?? 0)),
              const SizedBox(width: 6),
              Expanded(child: _buildHeroStat(Icons.receipt_long_outlined, 'Receipts', _stats['receipts'] ?? 0)),
              const SizedBox(width: 6),
              Expanded(child: _buildHeroStat(Icons.table_view_outlined, 'Excel', _stats['reports'] ?? 0)),
              const SizedBox(width: 6),
              Expanded(child: _buildHeroStat(Icons.terrain_outlined, 'Land', _stats['land'] ?? 0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(IconData icon, String label, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(height: 3),
          Text(
            '$count',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionRow(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.brandGreen : const Color(0xFF15803D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
            icon: const Icon(Icons.save_rounded, size: 20),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'បម្រុងទុកឥឡូវ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
            ),
            onPressed: _handleBackupNow,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
            icon: const Icon(Icons.cloud_upload_rounded, size: 20),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'រក្សាទុកលើ Cloud',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
            ),
            onPressed: () {
              if (_backups.isNotEmpty) {
                KoyframerStorageService.shareFile(_backups.first);
              } else {
                _handleBackupNow();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBackupsSectionHeader(bool isDark) {
    return Row(
      children: [
        Icon(
          Icons.history_rounded,
          size: 20,
          color: isDark ? const Color(0xFF4ADE80) : AppColors.textPrimary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'បញ្ជីឯកសារបម្រុងទុកក្នុង koyframer',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF18181B) : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${_backups.length} ឯកសារ',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey.shade300 : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackupsList(bool isDark) {
    if (_backups.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 48,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
              const SizedBox(height: 8),
              Text(
                'មិនទាន់មានឯកសារបម្រុងទុកនៅឡើយទេ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey.shade300 : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'សូមចុច «បម្រុងទុកឥឡូវ» ដើម្បីរក្សាទុកទិន្នន័យក្នុង Folder koyframer',
                style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade500 : Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _backups.map((file) {
        final name = p.basename(file.path);
        final ext = p.extension(file.path).toLowerCase();
        final isJson = ext == '.json';
        final sizeStr = _formatFileSize(file.lengthSync());
        final dateStr = DateFormat('dd/MM/yyyy HH:mm:ss').format(file.lastModifiedSync());
        final badgeColor = isJson ? const Color(0xFFD97706) : const Color(0xFF0284C7);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isJson ? Icons.data_object_rounded : Icons.storage_rounded,
                        color: badgeColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$dateStr • $sizeStr',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildFileActionBtn(
                        icon: Icons.cloud_upload_outlined,
                        label: 'Cloud',
                        color: const Color(0xFF0284C7),
                        isDark: isDark,
                        onTap: () => KoyframerStorageService.shareFile(file),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFileActionBtn(
                        icon: Icons.restore_rounded,
                        label: 'ស្ដារ',
                        color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
                        isDark: isDark,
                        onTap: () => _handleRestore(file),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildFileActionBtn(
                      icon: Icons.delete_outline_rounded,
                      label: 'លុប',
                      color: AppColors.error,
                      isDark: isDark,
                      onTap: () => _handleDeleteBackup(file),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFileActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudGuideCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1917) : const Color(0xFFFEFCE8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF854D0E).withValues(alpha: 0.5) : const Color(0xFFFEF08A),
        ),
      ),
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: isDark ? const Color(0xFFFACC15) : const Color(0xFFCA8A04),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ការណែនាំអំពី Cloud Phone & koyframer Folder',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isDark ? const Color(0xFFFDE047) : const Color(0xFF854D0E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '១. ឯកសារទាំងអស់ត្រូវបានរក្សាទុកក្នុង Folder «koyframer» (កន្លែងទាញយក/Downloads) លើទូរស័ព្ទរបស់អ្នក។\n'
            '២. អ្នកអាចប្រើប៊ូតុង «រក្សាទុកលើ Cloud» ដើម្បី Save ទៅកាន់ Google Drive, Telegram, Huawei Cloud ឬបញ្ជូនទៅកុំព្យូទ័រ។\n'
            '៣. ពេលដូរទូរស័ព្ទថ្មី គ្រាន់តែចម្លង Folder «koyframer» ឬឯកសារ Backup ចូលទូរស័ព្ទថ្មី រួចចុច «ស្ដារ» នោះទិន្នន័យទាំងអស់នឹងមកវិញភ្លាមៗ!',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF713F12),
            ),
          ),
        ],
      ),
    );
  }
}
