import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment.dart';
import '../services/hive_service.dart';
import 'package:uuid/uuid.dart';

final hiveServiceProvider = Provider((ref) => HiveService());

final appointmentsProvider = StateNotifierProvider<AppointmentNotifier, List<Appointment>>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return AppointmentNotifier(hiveService);
});

class AppointmentNotifier extends StateNotifier<List<Appointment>> {
  final HiveService _hiveService;
  static const int maxAppointmentsPerSlot = 3;

  AppointmentNotifier(this._hiveService) : super([]) {
    _loadAppointments();
  }

  void _loadAppointments() {
    state = _hiveService.getAllAppointments();
  }

  bool isSlotAvailable(DateTime date, String timeSlot) {
    final count = state.where((a) =>
      a.date.year == date.year &&
      a.date.month == date.month &&
      a.date.day == date.day &&
      a.timeSlot == timeSlot &&
      a.status != AppointmentStatus.cancelled
    ).length;
    return count < maxAppointmentsPerSlot;
  }

  Future<bool> addAppointment(Appointment appointment) async {
    // Check for past dates
    if (appointment.date.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return false;
    }

    // Check for slot availability
    if (!isSlotAvailable(appointment.date, appointment.timeSlot)) {
      return false;
    }

    await _hiveService.saveAppointment(appointment);
    _loadAppointments();
    return true;
  }

  Future<void> updateAppointmentStatus(String id, AppointmentStatus status) async {
    final appointment = state.firstWhere((a) => a.appointmentId == id);
    final updated = appointment.copyWith(status: status);
    await _hiveService.saveAppointment(updated);
    _loadAppointments();
  }

  Future<void> deleteAppointment(String id) async {
    await _hiveService.deleteAppointment(id);
    _loadAppointments();
  }

  Future<void> updateSyncStatus(String id, bool isSynced) async {
    final appointment = state.firstWhere((a) => a.appointmentId == id);
    final updated = appointment.copyWith(isSynced: isSynced);
    await _hiveService.saveAppointment(updated);
    _loadAppointments();
  }

  Future<void> rescheduleAppointment(String id, DateTime newDate, String newSlot) async {
    final appointment = state.firstWhere((a) => a.appointmentId == id);
    
    // Recalculate queue position for the new date
    final newQueuePosition = state.where((a) => 
      a.date.year == newDate.year && 
      a.date.month == newDate.month && 
      a.date.day == newDate.day &&
      a.status != AppointmentStatus.cancelled &&
      a.appointmentId != id
    ).length + 1;

    final updated = appointment.copyWith(
      date: newDate, 
      timeSlot: newSlot,
      queuePosition: newQueuePosition,
    );
    await _hiveService.saveAppointment(updated);
    _loadAppointments();
  }
}

String generateAppointmentId() {
  final now = DateTime.now();
  final dateStr = "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
  final random = const Uuid().v4().substring(0, 4).toUpperCase();
  return "APT-$dateStr-$random";
}
