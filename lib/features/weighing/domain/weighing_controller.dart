import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../backup/data/koyframer_storage_service.dart';

/// Represents a single bag weight entry with exact timestamp.
class BagWeightEntry {
  final int bagNumber;
  final double weightKg;
  final DateTime createdAt;

  BagWeightEntry({
    required this.bagNumber,
    required this.weightKg,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  BagWeightEntry copyWith({
    int? bagNumber,
    double? weightKg,
    DateTime? createdAt,
  }) {
    return BagWeightEntry(
      bagNumber: bagNumber ?? this.bagNumber,
      weightKg: weightKg ?? this.weightKg,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Represents the calculation summary for a weighing session.
class WeighingCalculation {
  final int totalBags;
  final double grossWeight;
  final double deductionKg;
  final double deductionPercent;
  final double totalDeduction;
  final double netWeight;
  final int pricePerKg;
  final int grossAmount;
  final int additionalCharges;
  final int discount;
  final int finalAmount;
  final int amountPaid;
  final int remaining;

  const WeighingCalculation({
    this.totalBags = 0,
    this.grossWeight = 0.0,
    this.deductionKg = 0.0,
    this.deductionPercent = 0.0,
    this.totalDeduction = 0.0,
    this.netWeight = 0.0,
    this.pricePerKg = 0,
    this.grossAmount = 0,
    this.additionalCharges = 0,
    this.discount = 0,
    this.finalAmount = 0,
    this.amountPaid = 0,
    this.remaining = 0,
  });
}

/// The possible statuses for a weighing session.
enum SessionStatus { draft, completed }

/// Complete state for a weighing session.
class WeighingSessionState {
  final String uuid;
  final int? sessionId;
  final int? customerId;
  final String? customerName;
  final int? riceTypeId;
  final String? riceTypeName;
  final int pricePerKg;
  final DateTime date;
  final List<BagWeightEntry> bags;
  final double weightDeductionKg;
  final double weightDeductionPercent;
  final bool deductionIsPercent;
  final int additionalCharges;
  final int discount;
  final int amountPaid;
  final double? exchangeRateUsd;
  final String notes;
  final SessionStatus status;
  final WeighingCalculation calculation;
  final String currentInput;
  final List<UndoAction> _undoStack;

  const WeighingSessionState({
    required this.uuid,
    this.sessionId,
    this.customerId,
    this.customerName,
    this.riceTypeId,
    this.riceTypeName,
    this.pricePerKg = 0,
    required this.date,
    this.bags = const [],
    this.weightDeductionKg = 0.0,
    this.weightDeductionPercent = 0.0,
    this.deductionIsPercent = false,
    this.additionalCharges = 0,
    this.discount = 0,
    this.amountPaid = 0,
    this.exchangeRateUsd,
    this.notes = '',
    this.status = SessionStatus.draft,
    this.calculation = const WeighingCalculation(),
    this.currentInput = '0',
    List<UndoAction> undoStack = const [],
  }) : _undoStack = undoStack;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get isDraft => status == SessionStatus.draft;
  bool get isCompleted => status == SessionStatus.completed;
  bool get hasBags => bags.isNotEmpty;
  int get nextBagNumber => bags.length + 1;
  double get currentInputWeight => double.tryParse(currentInput) ?? 0.0;
  int get currentBagValue => (currentInputWeight * (pricePerKg > 0 ? pricePerKg : 1200)).round();

  WeighingSessionState copyWith({
    String? uuid,
    int? sessionId,
    int? customerId,
    String? customerName,
    int? riceTypeId,
    String? riceTypeName,
    int? pricePerKg,
    DateTime? date,
    List<BagWeightEntry>? bags,
    double? weightDeductionKg,
    double? weightDeductionPercent,
    bool? deductionIsPercent,
    int? additionalCharges,
    int? discount,
    int? amountPaid,
    double? exchangeRateUsd,
    String? notes,
    SessionStatus? status,
    WeighingCalculation? calculation,
    String? currentInput,
    List<UndoAction>? undoStack,
    bool clearCustomer = false,
    bool clearRiceType = false,
    bool clearExchangeRate = false,
    bool clearSessionId = false,
  }) {
    return WeighingSessionState(
      uuid: uuid ?? this.uuid,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      customerId: clearCustomer ? null : (customerId ?? this.customerId),
      customerName:
          clearCustomer ? null : (customerName ?? this.customerName),
      riceTypeId: clearRiceType ? null : (riceTypeId ?? this.riceTypeId),
      riceTypeName:
          clearRiceType ? null : (riceTypeName ?? this.riceTypeName),
      pricePerKg: pricePerKg ?? this.pricePerKg,
      date: date ?? this.date,
      bags: bags ?? this.bags,
      weightDeductionKg: weightDeductionKg ?? this.weightDeductionKg,
      weightDeductionPercent:
          weightDeductionPercent ?? this.weightDeductionPercent,
      deductionIsPercent: deductionIsPercent ?? this.deductionIsPercent,
      additionalCharges: additionalCharges ?? this.additionalCharges,
      discount: discount ?? this.discount,
      amountPaid: amountPaid ?? this.amountPaid,
      exchangeRateUsd: clearExchangeRate
          ? null
          : (exchangeRateUsd ?? this.exchangeRateUsd),
      notes: notes ?? this.notes,
      status: status ?? this.status,
      calculation: calculation ?? this.calculation,
      currentInput: currentInput ?? this.currentInput,
      undoStack: undoStack ?? _undoStack,
    );
  }
}

/// Types of undo-able actions.
enum UndoActionType { addBag, removeBag, editBag }

/// Represents an undo-able action.
class UndoAction {
  final UndoActionType type;
  final int bagIndex;
  final BagWeightEntry? previousEntry;
  final BagWeightEntry? newEntry;

  const UndoAction({
    required this.type,
    required this.bagIndex,
    this.previousEntry,
    this.newEntry,
  });
}

/// Controller managing the weighing session state and business logic.
class WeighingController extends StateNotifier<WeighingSessionState> {
  final bool enableDraftPersistence;

  WeighingController({this.enableDraftPersistence = true})
      : super(WeighingSessionState(
          uuid: const Uuid().v4(),
          date: DateTime.now(),
        )) {
    if (enableDraftPersistence) {
      _restoreDraftIfAvailable();
    }
  }

  // ─── Keypad Input Operations ───

  void appendInput(String char) {
    var cur = state.currentInput;
    if (char == '.') {
      if (cur.contains('.')) return;
      if (cur.isEmpty) {
        cur = '0.';
      } else {
        cur = '$cur.';
      }
    } else if (char == '00') {
      if (cur == '0' || cur.isEmpty) {
        cur = '0';
      } else {
        cur = '$cur$char';
      }
    } else {
      if (cur == '0') {
        cur = char;
      } else {
        cur = '$cur$char';
      }
    }
    state = state.copyWith(currentInput: cur);
  }

  void backspaceInput() {
    var cur = state.currentInput;
    if (cur.length <= 1) {
      cur = '0';
    } else {
      cur = cur.substring(0, cur.length - 1);
    }
    state = state.copyWith(currentInput: cur);
  }

  void clearInput() {
    state = state.copyWith(currentInput: '0');
  }

  bool submitCurrentInput() {
    final weight = double.tryParse(state.currentInput);
    if (weight == null || weight <= 0) return false;
    addBagWeight(weight);
    state = state.copyWith(currentInput: '0');
    return true;
  }

  // ─── Bag Operations ───

  /// Add a new bag weight. Returns the bag number assigned.
  int addBagWeight(double weightKg) {
    final nextBagNumber =
        state.bags.isEmpty ? 1 : state.bags.last.bagNumber + 1;
    final entry = BagWeightEntry(
      bagNumber: nextBagNumber,
      weightKg: weightKg,
    );
    final updatedBags = [...state.bags, entry];
    final undoAction = UndoAction(
      type: UndoActionType.addBag,
      bagIndex: updatedBags.length - 1,
      newEntry: entry,
    );

    state = state.copyWith(
      bags: updatedBags,
      undoStack: [...state._undoStack, undoAction],
    );
    _recalculate();
    _autoSaveDraft();
    return nextBagNumber;
  }

  /// Remove a bag weight by index.
  void removeBagWeight(int index) {
    if (index < 0 || index >= state.bags.length) return;

    final removedEntry = state.bags[index];
    final updatedBags = List<BagWeightEntry>.from(state.bags)..removeAt(index);

    // Renumber bags
    final renumbered = <BagWeightEntry>[];
    for (var i = 0; i < updatedBags.length; i++) {
      renumbered.add(updatedBags[i].copyWith(bagNumber: i + 1));
    }

    final undoAction = UndoAction(
      type: UndoActionType.removeBag,
      bagIndex: index,
      previousEntry: removedEntry,
    );

    state = state.copyWith(
      bags: renumbered,
      undoStack: [...state._undoStack, undoAction],
    );
    _recalculate();
    _autoSaveDraft();
  }

  /// Edit a bag weight by index.
  void editBagWeight(int index, double newWeight) {
    if (index < 0 || index >= state.bags.length) return;

    final previousEntry = state.bags[index];
    final updatedBags = List<BagWeightEntry>.from(state.bags);
    updatedBags[index] = previousEntry.copyWith(weightKg: newWeight);

    final undoAction = UndoAction(
      type: UndoActionType.editBag,
      bagIndex: index,
      previousEntry: previousEntry,
      newEntry: updatedBags[index],
    );

    state = state.copyWith(
      bags: updatedBags,
      undoStack: [...state._undoStack, undoAction],
    );
    _recalculate();
    _autoSaveDraft();
  }

  /// Undo the last action.
  void undo() {
    if (!state.canUndo) return;

    final undoStack = List<UndoAction>.from(state._undoStack);
    final action = undoStack.removeLast();

    var bags = List<BagWeightEntry>.from(state.bags);

    switch (action.type) {
      case UndoActionType.addBag:
        // Remove the last added bag
        if (bags.isNotEmpty) {
          bags.removeLast();
        }
        break;
      case UndoActionType.removeBag:
        // Re-insert the removed bag
        if (action.previousEntry != null) {
          bags.insert(action.bagIndex, action.previousEntry!);
          // Renumber bags
          bags = [
            for (var i = 0; i < bags.length; i++)
              bags[i].copyWith(bagNumber: i + 1),
          ];
        }
        break;
      case UndoActionType.editBag:
        // Restore the previous value
        if (action.previousEntry != null &&
            action.bagIndex < bags.length) {
          bags[action.bagIndex] = action.previousEntry!;
        }
        break;
    }

    state = state.copyWith(bags: bags, undoStack: undoStack);
    _recalculate();
    _autoSaveDraft();
  }

  // ─── Session Fields ───

  void setCustomer(int? customerId, String? customerName) {
    if (customerId == null) {
      state = state.copyWith(clearCustomer: true);
    } else {
      state = state.copyWith(
          customerId: customerId, customerName: customerName);
    }
    _autoSaveDraft();
  }

  void setRiceType(int? riceTypeId, String? riceTypeName, int? defaultPrice) {
    if (riceTypeId == null) {
      state = state.copyWith(clearRiceType: true);
    } else {
      state = state.copyWith(
        riceTypeId: riceTypeId,
        riceTypeName: riceTypeName,
        pricePerKg: defaultPrice ?? state.pricePerKg,
      );
      _recalculate();
    }
    _autoSaveDraft();
  }

  void setPricePerKg(int price) {
    state = state.copyWith(pricePerKg: price);
    _recalculate();
    _autoSaveDraft();
  }

  void setDate(DateTime date) {
    state = state.copyWith(date: date);
    _autoSaveDraft();
  }

  void setWeightDeductionKg(double kg) {
    state = state.copyWith(weightDeductionKg: kg, deductionIsPercent: false);
    _recalculate();
    _autoSaveDraft();
  }

  void setWeightDeductionPercent(double percent) {
    state = state.copyWith(
        weightDeductionPercent: percent, deductionIsPercent: true);
    _recalculate();
    _autoSaveDraft();
  }

  void setDeductionMode(bool isPercent) {
    state = state.copyWith(deductionIsPercent: isPercent);
    _recalculate();
    _autoSaveDraft();
  }

  void setAdditionalCharges(int charges) {
    state = state.copyWith(additionalCharges: charges);
    _recalculate();
    _autoSaveDraft();
  }

  void setDiscount(int discount) {
    state = state.copyWith(discount: discount);
    _recalculate();
    _autoSaveDraft();
  }

  void setAmountPaid(int paid) {
    state = state.copyWith(amountPaid: paid);
    _recalculate();
    _autoSaveDraft();
  }

  void setExchangeRate(double? rate) {
    if (rate == null) {
      state = state.copyWith(clearExchangeRate: true);
    } else {
      state = state.copyWith(exchangeRateUsd: rate);
    }
    _autoSaveDraft();
  }

  void setNotes(String notes) {
    state = state.copyWith(notes: notes);
    _autoSaveDraft();
  }

  // ─── Session Lifecycle ───

  /// Complete the session.
  void completeSession() {
    state = state.copyWith(status: SessionStatus.completed);
    if (enableDraftPersistence) {
      KoyframerStorageService.clearDraftSession();
    }
  }

  /// Reset to a fresh session.
  void resetSession() {
    state = WeighingSessionState(
      uuid: const Uuid().v4(),
      date: DateTime.now(),
    );
    if (enableDraftPersistence) {
      KoyframerStorageService.clearDraftSession();
    }
  }

  /// Load an existing session for editing.
  void loadSession({
    required int sessionId,
    required String uuid,
    int? customerId,
    String? customerName,
    int? riceTypeId,
    String? riceTypeName,
    required int pricePerKg,
    required DateTime date,
    required List<BagWeightEntry> bags,
    double weightDeductionKg = 0.0,
    double weightDeductionPercent = 0.0,
    bool deductionIsPercent = false,
    int additionalCharges = 0,
    int discount = 0,
    int amountPaid = 0,
    double? exchangeRateUsd,
    String notes = '',
    SessionStatus status = SessionStatus.draft,
  }) {
    state = WeighingSessionState(
      uuid: uuid,
      sessionId: sessionId,
      customerId: customerId,
      customerName: customerName,
      riceTypeId: riceTypeId,
      riceTypeName: riceTypeName,
      pricePerKg: pricePerKg,
      date: date,
      bags: bags,
      weightDeductionKg: weightDeductionKg,
      weightDeductionPercent: weightDeductionPercent,
      deductionIsPercent: deductionIsPercent,
      additionalCharges: additionalCharges,
      discount: discount,
      amountPaid: amountPaid,
      exchangeRateUsd: exchangeRateUsd,
      notes: notes,
      status: status,
    );
    _recalculate();
    _autoSaveDraft();
  }

  /// Update the linked database session ID (e.g., after saving & continuing).
  void setSessionId(int? sessionId) {
    state = state.copyWith(
      sessionId: sessionId,
      clearSessionId: sessionId == null,
    );
    _autoSaveDraft();
  }

  // ─── Calculation Engine ───

  /// Recalculate all totals from bag weights and deductions.
  /// NEVER rounds individual weights before summing.
  void _recalculate() {
    final totalBags = state.bags.length;

    // Sum all bag weights WITHOUT rounding individual values
    double grossWeight = 0.0;
    for (final bag in state.bags) {
      grossWeight += bag.weightKg;
    }

    // Calculate deductions
    double totalDeduction;
    double deductionKg;
    double deductionPercent;

    if (state.deductionIsPercent) {
      deductionPercent = state.weightDeductionPercent;
      deductionKg = 0.0;
      totalDeduction = grossWeight * deductionPercent / 100.0;
    } else {
      deductionKg = state.weightDeductionKg;
      deductionPercent = 0.0;
      totalDeduction = deductionKg;
    }

    final netWeight = grossWeight - totalDeduction;

    // Calculate amounts (KHR stored as int)
    final grossAmount = (netWeight * state.pricePerKg).round();
    final finalAmount =
        grossAmount + state.additionalCharges - state.discount;
    final remaining = finalAmount - state.amountPaid;

    state = state.copyWith(
      calculation: WeighingCalculation(
        totalBags: totalBags,
        grossWeight: grossWeight,
        deductionKg: deductionKg,
        deductionPercent: deductionPercent,
        totalDeduction: totalDeduction,
        netWeight: netWeight,
        pricePerKg: state.pricePerKg,
        grossAmount: grossAmount,
        additionalCharges: state.additionalCharges,
        discount: state.discount,
        finalAmount: finalAmount,
        amountPaid: state.amountPaid,
        remaining: remaining,
      ),
    );
  }

  // ─── Auto-Save & Restore Draft ───

  /// Automatically persists the draft weighing session to `koyframer/drafts/current_weighing_session.json`
  /// so closing the app, switching apps, or restarting the phone never loses entered bags.
  Future<void> _autoSaveDraft() async {
    if (!enableDraftPersistence || state.status != SessionStatus.draft) return;
    try {
      final draftPayload = {
        'uuid': state.uuid,
        'sessionId': state.sessionId,
        'customerId': state.customerId,
        'customerName': state.customerName,
        'riceTypeId': state.riceTypeId,
        'riceTypeName': state.riceTypeName,
        'pricePerKg': state.pricePerKg,
        'date': state.date.toIso8601String(),
        'bags': state.bags.map((b) => {
          'bagNumber': b.bagNumber,
          'weightKg': b.weightKg,
          'createdAt': b.createdAt.toIso8601String(),
        }).toList(),
        'weightDeductionKg': state.weightDeductionKg,
        'weightDeductionPercent': state.weightDeductionPercent,
        'deductionIsPercent': state.deductionIsPercent,
        'additionalCharges': state.additionalCharges,
        'discount': state.discount,
        'amountPaid': state.amountPaid,
        'exchangeRateUsd': state.exchangeRateUsd,
        'notes': state.notes,
        'status': 'draft',
        'savedAt': DateTime.now().toIso8601String(),
      };
      await KoyframerStorageService.saveDraftSessionJson(draftPayload);
    } catch (e) {
      debugPrint('AutoSave draft error: $e');
    }
  }

  /// Automatically restores the unfinished draft on controller initialization.
  Future<void> _restoreDraftIfAvailable() async {
    try {
      final draft = await KoyframerStorageService.loadDraftSessionJson();
      if (draft != null) {
        final rawBags = draft['bags'] as List?;
        final bagsList = <BagWeightEntry>[];
        if (rawBags != null) {
          for (final b in rawBags) {
            if (b is Map<String, dynamic>) {
              bagsList.add(
                BagWeightEntry(
                  bagNumber: b['bagNumber'] as int? ?? (bagsList.length + 1),
                  weightKg: (b['weightKg'] as num?)?.toDouble() ?? 0.0,
                  createdAt: b['createdAt'] != null
                      ? DateTime.tryParse(b['createdAt'] as String)
                      : null,
                ),
              );
            }
          }
        }

        // Only restore if there is meaningful draft data
        if (bagsList.isNotEmpty || draft['customerId'] != null || draft['pricePerKg'] != null) {
          state = state.copyWith(
            uuid: draft['uuid'] as String? ?? state.uuid,
            sessionId: draft['sessionId'] as int?,
            customerId: draft['customerId'] as int?,
            customerName: draft['customerName'] as String?,
            riceTypeId: draft['riceTypeId'] as int?,
            riceTypeName: draft['riceTypeName'] as String?,
            pricePerKg: draft['pricePerKg'] as int? ?? state.pricePerKg,
            date: draft['date'] != null
                ? DateTime.tryParse(draft['date'] as String) ?? state.date
                : state.date,
            bags: bagsList,
            weightDeductionKg: (draft['weightDeductionKg'] as num?)?.toDouble() ?? 0.0,
            weightDeductionPercent: (draft['weightDeductionPercent'] as num?)?.toDouble() ?? 0.0,
            deductionIsPercent: draft['deductionIsPercent'] as bool? ?? false,
            additionalCharges: draft['additionalCharges'] as int? ?? 0,
            discount: draft['discount'] as int? ?? 0,
            amountPaid: draft['amountPaid'] as int? ?? 0,
            exchangeRateUsd: (draft['exchangeRateUsd'] as num?)?.toDouble(),
            notes: draft['notes'] as String? ?? '',
            status: SessionStatus.draft,
          );
          _recalculate();
        }
      }
    } catch (e) {
      debugPrint('Restore draft error: $e');
    }
  }
}
