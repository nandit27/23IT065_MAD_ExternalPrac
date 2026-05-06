import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/queue_state.dart';
import '../services/hive_service.dart';
import 'appointments_provider.dart';

final queueProvider = StateNotifierProvider<QueueNotifier, QueueState>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return QueueNotifier(hiveService);
});

class QueueNotifier extends StateNotifier<QueueState> {
  final HiveService _hiveService;

  QueueNotifier(this._hiveService)
      : super(QueueState(lastUpdated: DateTime.now())) {
    _loadQueueState();
  }

  void _loadQueueState() {
    final savedState = _hiveService.getQueueState();
    if (savedState != null) {
      state = savedState;
    } else {
      state = QueueState(lastUpdated: DateTime.now());
      _hiveService.saveQueueState(state);
    }
  }

  Future<void> nextToken() async {
    state = state.copyWith(
      currentToken: state.currentToken + 1,
      lastUpdated: DateTime.now(),
    );
    await _hiveService.saveQueueState(state);
  }

  Future<void> updateTotalInQueue(int total) async {
    state = state.copyWith(
      totalInQueue: total,
      lastUpdated: DateTime.now(),
    );
    await _hiveService.saveQueueState(state);
  }
}
