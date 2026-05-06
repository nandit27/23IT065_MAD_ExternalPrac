import 'package:hive/hive.dart';

part 'appointment.g.dart';

@HiveType(typeId: 0)
enum AppointmentStatus {
  @HiveField(0)
  scheduled,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
  @HiveField(3)
  cancelled,
}

@HiveType(typeId: 1)
class Appointment extends HiveObject {
  @HiveField(0)
  final String appointmentId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String serviceType;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String timeSlot;

  @HiveField(5)
  AppointmentStatus status;

  @HiveField(6)
  final int queuePosition;

  @HiveField(7)
  final int estimatedWaitMinutes;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  final String? notes;

  Appointment({
    required this.appointmentId,
    required this.name,
    required this.serviceType,
    required this.date,
    required this.timeSlot,
    this.status = AppointmentStatus.scheduled,
    required this.queuePosition,
    required this.estimatedWaitMinutes,
    required this.createdAt,
    this.isSynced = false,
    this.notes,
  });

  Appointment copyWith({
    String? name,
    String? serviceType,
    DateTime? date,
    String? timeSlot,
    AppointmentStatus? status,
    int? queuePosition,
    int? estimatedWaitMinutes,
    bool? isSynced,
    String? notes,
  }) {
    return Appointment(
      appointmentId: this.appointmentId,
      name: name ?? this.name,
      serviceType: serviceType ?? this.serviceType,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      queuePosition: queuePosition ?? this.queuePosition,
      estimatedWaitMinutes: estimatedWaitMinutes ?? this.estimatedWaitMinutes,
      createdAt: this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      notes: notes ?? this.notes,
    );
  }
}
