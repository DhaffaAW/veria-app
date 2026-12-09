import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart' hide ScanResult, ScanStatus;
import '../data/validator_service.dart';
import '../domain/scan_result.dart';

final validatorServiceProvider = Provider<ValidatorService>((ref) {
  final ticketService = ref.watch(ticketServiceProvider);
  return ValidatorService(
    FirebaseFirestore.instance,
    ticketService: ticketService,
  );
});

class ValidatorState {
  const ValidatorState({
    this.selectedEventId,
    this.isLoading = false,
    this.lastResult,
    this.errorMessage,
  });

  final String? selectedEventId;
  final bool isLoading;
  final ScanResult? lastResult;
  final String? errorMessage;

  ValidatorState copyWith({
    String? selectedEventId,
    bool? isLoading,
    ScanResult? lastResult,
    String? errorMessage,
    bool clearResult = false,
  }) {
    return ValidatorState(
      selectedEventId: selectedEventId ?? this.selectedEventId,
      isLoading: isLoading ?? this.isLoading,
      lastResult: clearResult ? null : (lastResult ?? this.lastResult),
      errorMessage: errorMessage,
    );
  }
}

class ValidatorNotifier extends StateNotifier<ValidatorState> {
  ValidatorNotifier(this._service, this._ref) : super(const ValidatorState());

  final ValidatorService _service;
  final Ref _ref;

  void selectEvent(String eventId) {
    state = state.copyWith(selectedEventId: eventId, clearResult: true);
  }

  void clearResult() {
    state = state.copyWith(clearResult: true);
  }

  Future<ScanResult> validateCode(
    String code,
    String panitiaUid, {
    String? eventId,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final targetEventId = eventId ?? state.selectedEventId;
      final result = await _service.validateCode(
        code.trim().toUpperCase(),
        panitiaUid,
        eventId: targetEventId,
      );
      state = state.copyWith(isLoading: false, lastResult: result);
      if (result.status == ScanStatus.valid) {
        _ref.invalidate(userTicketsProvider);
      }
      return result;
    } catch (e) {
      const fallback = ScanResult(status: ScanStatus.notFound);
      state = state.copyWith(
        isLoading: false,
        lastResult: fallback,
        errorMessage: e.toString(),
      );
      return fallback;
    }
  }
}

final validatorProvider =
    StateNotifierProvider<ValidatorNotifier, ValidatorState>((ref) {
  final service = ref.watch(validatorServiceProvider);
  return ValidatorNotifier(service, ref);
});
