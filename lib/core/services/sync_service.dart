import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment.dart';
import '../providers/appointments_provider.dart';
import 'dart:async';

final syncServiceProvider = Provider((ref) => SyncService(ref));

class SyncService {
  final Ref _ref;
  Timer? _syncTimer;

  SyncService(this._ref) {
    _startSyncTimer();
  }

  void _startSyncTimer() {
    // Check for unsynced appointments every 60 seconds
    _syncTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      syncNow();
    });
  }

  Future<void> syncNow() async {
    final appointments = _ref.read(appointmentsProvider);
    final unsynced = appointments.where((a) => !a.isSynced).toList();

    if (unsynced.isEmpty) return;

    print('Syncing ${unsynced.length} appointments to backend...');
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Mark as synced in local storage
    for (final appt in unsynced) {
      await _ref.read(appointmentsProvider.notifier).updateSyncStatus(appt.appointmentId, true);
    }
    
    print('Sync completed successfully.');
  }

  void dispose() {
    _syncTimer?.cancel();
  }
}
