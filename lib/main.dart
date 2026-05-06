import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'core/services/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'core/models/appointment.dart';
import 'core/models/queue_state.dart';
import 'app_router.dart';
import 'core/services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await HiveService.init();

  // Seed Data if empty
  final hiveService = HiveService();
  if (hiveService.appointmentsBox.isEmpty) {
    final now = DateTime.now();
    final seedAppointments = [
      Appointment(
        appointmentId: "APT-${DateFormat('yyyyMMdd').format(now)}-SEED1",
        name: "John Doe",
        serviceType: "Consultation",
        date: now,
        timeSlot: "09:00 AM - 09:30 AM",
        status: AppointmentStatus.inProgress,
        queuePosition: 1,
        estimatedWaitMinutes: 0,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Appointment(
        appointmentId: "APT-${DateFormat('yyyyMMdd').format(now)}-SEED2",
        name: "Jane Smith",
        serviceType: "Haircut",
        date: now,
        timeSlot: "10:00 AM - 10:30 AM",
        status: AppointmentStatus.scheduled,
        queuePosition: 2,
        estimatedWaitMinutes: 15,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      Appointment(
        appointmentId: "APT-${DateFormat('yyyyMMdd').format(now.add(const Duration(days: 1)))}-SEED3",
        name: "Bob Wilson",
        serviceType: "Document Pickup",
        date: now.add(const Duration(days: 1)),
        timeSlot: "11:00 AM - 11:30 AM",
        status: AppointmentStatus.scheduled,
        queuePosition: 1,
        estimatedWaitMinutes: 0,
        createdAt: now,
      ),
    ];

    for (var appt in seedAppointments) {
      await hiveService.saveAppointment(appt);
    }

    await hiveService.saveQueueState(QueueState(
      currentToken: 1,
      totalInQueue: 2,
      lastUpdated: now,
    ));
  }
  
  runApp(
    const ProviderScope(
      child: QueueSmartApp(),
    ),
  );
}

class QueueSmartApp extends ConsumerWidget {
  const QueueSmartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize sync service
    ref.read(syncServiceProvider);

    return MaterialApp.router(
      title: 'QueueSmart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
