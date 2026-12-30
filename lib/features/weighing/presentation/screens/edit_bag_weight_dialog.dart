import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

/// Dialog to edit a single bag's weight.
class EditBagWeightDialog extends StatefulWidget {
  const EditBagWeightDialog({
    super.key,
    required this.bagNumber,
    required this.currentWeight,
  });

  final int bagNumber;
  final double currentWeight;

  static Future<double?> show({
    required BuildContext context,
    required int bagNumber,
    required double currentWeight,
  }) {
    return showDialog<double>(
      context: context,
      useRootNavigator: true,
      builder: (context) => EditBagWeightDialog(
        bagNumber: bagNumber,
        currentWeight: currentWeight,
      ),
    );
  }

  @override
  State<EditBagWeightDialog> createState() => _EditBagWeightDialogState();
}

class _EditBagWeightDialogState extends State<EditBagWeightDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentWeight.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final weight = double.tryParse(_controller.text.trim());
    if (weight == null || weight <= 0 || weight > AppConstants.maxReasonableWeight) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលទម្ងន់ត្រឹមត្រូវ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    Navigator.of(context).pop(weight);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      title: Text(
        'កែប្រែទម្ងន់បាវទី ${widget.bagNumber}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              suffixText: 'kg',
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('បោះបង់', style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('រក្សាទុក'),
        ),
      ],
    );
  }
}

