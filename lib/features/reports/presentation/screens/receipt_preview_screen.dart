import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../backup/data/koyframer_storage_service.dart';
import '../../../weighing/domain/bag_weight_model.dart';
import '../../../weighing/domain/session_summary_model.dart';
import '../../../weighing/domain/weighing_providers.dart';
import '../../../weighing/domain/weighing_session_model.dart';
import '../../data/excel_export_service.dart';
import '../../data/receipt_generator.dart';

/// Screen allowing the user to preview, save as image (Summary or Full) to phone, print, or share the weighing receipt.
class ReceiptPreviewScreen extends ConsumerStatefulWidget {
  const ReceiptPreviewScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends ConsumerState<ReceiptPreviewScreen> {
  bool _isSummaryOnly = false;
  bool _isSavingImage = false;

  Future<void> _saveImageToPhone({required bool isSummaryOnly}) async {
    setState(() => _isSavingImage = true);
    try {
      final repo = ref.read(weighingRepositoryProvider);
      final session = await repo.getSessionById(widget.sessionId);
      final bags = await repo.getBagsBySession(widget.sessionId);
      final summary = await repo.calculateSessionSummary(widget.sessionId);
      if (session == null) return;

      final savedPath = await ExcelExportService.saveReceiptToPhoneGallery(
        session: session,
        bags: bags,
        summary: summary,
        isSummaryOnly: isSummaryOnly,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ បានរក្សាទុករូបភាព (${isSummaryOnly ? "សង្ខេប" : "ពេញ"}) ចូលទូរស័ព្ទ: $savedPath'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('បរាជ័យក្នុងការរក្សាទុករូបភាព: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingImage = false);
    }
  }

  Future<void> _savePdfToKoyframer() async {
    try {
      final repo = ref.read(weighingRepositoryProvider);
      final session = await repo.getSessionById(widget.sessionId);
      final bags = await repo.getBagsBySession(widget.sessionId);
      final summary = await repo.calculateSessionSummary(widget.sessionId);
      if (session == null) return;

      final pdfBytes = await ReceiptGenerator.generateReceiptPdf(
        session: session,
        bags: bags,
        summary: summary,
        isSummaryOnly: _isSummaryOnly,
      );
      final savedFile = await KoyframerStorageService.saveReceiptPdf(pdfBytes, '${session.id}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ បានរក្សាទុក PDF ក្នុង Folder koyframer/receipts/ (${p.basename(savedFile.path)})'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('បរាជ័យក្នុងការរក្សាទុក: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(weighingRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('បង្កាន់ដៃថ្លឹងស្រូវ'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: _isSavingImage
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.save_alt_rounded),
            tooltip: 'រក្សាទុកជារូបភាពចូលទូរស័ព្ទ',
            onPressed: _isSavingImage ? null : () => _saveImageToPhone(isSummaryOnly: _isSummaryOnly),
          ),
          IconButton(
            icon: const Icon(Icons.folder_special_outlined),
            tooltip: 'រក្សាទុក PDF ក្នុង koyframer',
            onPressed: _savePdfToKoyframer,
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary vs Full toggle bar + quick Save to Phone buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141418) : Colors.white,
              border: Border(
                bottom: BorderSide(color: isDark ? const Color(0xFF27272A) : AppColors.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: false,
                        label: Text('ពេញ', style: TextStyle(fontSize: 12)),
                        icon: Icon(Icons.receipt_long, size: 16),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Text('សង្ខេប', style: TextStyle(fontSize: 12)),
                        icon: Icon(Icons.summarize_outlined, size: 16),
                      ),
                    ],
                    selected: {_isSummaryOnly},
                    onSelectionChanged: (val) => setState(() => _isSummaryOnly = val.first),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.save_alt_rounded, size: 17),
                  label: const Text('រក្សាទុករូប', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onPressed: _isSavingImage ? null : () => _saveImageToPhone(isSummaryOnly: _isSummaryOnly),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: Future.wait([
                repo.getSessionById(widget.sessionId),
                repo.getBagsBySession(widget.sessionId),
                repo.calculateSessionSummary(widget.sessionId),
              ]),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Center(child: Text('កំហុសក្នុងការបង្កើតបង្កាន់ដៃ: ${snapshot.error}'));
                }

                final session = snapshot.data![0] as WeighingSessionModel?;
                final bags = snapshot.data![1] as List<BagWeightModel>;
                final summary = snapshot.data![2] as SessionSummaryModel;

                if (session == null) {
                  return const Center(child: Text('រកមិនឃើញទិន្នន័យប្រតិបត្តិការទេ'));
                }

                return PdfPreview(
                  key: ValueKey('pdf_preview_${widget.sessionId}_$_isSummaryOnly'),
                  build: (format) => ReceiptGenerator.generateReceiptPdf(
                    session: session,
                    bags: bags,
                    summary: summary,
                    isSummaryOnly: _isSummaryOnly,
                  ),
                  canChangeOrientation: false,
                  canChangePageFormat: false,
                  canDebug: false,
                  pdfFileName: 'receipt_${_isSummaryOnly ? "summary" : "full"}_#${session.id}.pdf',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
