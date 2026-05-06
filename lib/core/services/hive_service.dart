import 'package:hive_flutter/hive_flutter.dart';
import '../models/appointment.dart';
import '../models/queue_state.dart';

class HiveService {
  static const String appointmentsBoxName = 'appointments';
  static const String queueStateBoxName = 'queue_state';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(AppointmentStatusAdapter());
    Hive.registerAdapter(AppointmentAdapter());
    Hive.registerAdapter(QueueStateAdapter());

    // Open Boxes
    await Hive.openBox<Appointment>(appointmentsBoxName);
    await Hive.openBox<QueueState>(queueStateBoxName);
  }

  Box<Appointment> get appointmentsBox => Hive.box<Appointment>(appointmentsBoxName);
  Box<QueueState> get queueStateBox => Hive.box<QueueState>(queueStateBoxName);

  List<Appointment> getAllAppointments() {
    return appointmentsBox.values.toList();
  }

  Future<void> saveAppointment(Appointment appointment) async {
    print('Hive: Saving appointment ${appointment.appointmentId} with status ${appointment.status}');
    await appointmentsBox.put(appointment.appointmentId, appointment);
  }

  Future<void> deleteAppointment(String id) async {
    print('Hive: Deleting appointment $id');
    await appointmentsBox.delete(id);
  }

  QueueState? getQueueState() {
    return queueStateBox.get('current');
  }

  Future<void> saveQueueState(QueueState state) async {
    await queueStateBox.put('current', state);
  }
}
