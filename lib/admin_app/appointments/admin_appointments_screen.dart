import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/appointments_provider.dart';
import '../../core/models/appointment.dart';

class AdminAppointmentsScreen extends ConsumerWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(appointmentsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('All Appointments'),
        backgroundColor: AppTheme.background,
      ),
      body: appointments.isEmpty
          ? const Center(child: Text('No appointments found'))
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appt = appointments[index];
                return _AdminApptListItem(appointment: appt);
              },
            ),
    );
  }
}

class _AdminApptListItem extends ConsumerWidget {
  final Appointment appointment;

  const _AdminApptListItem({required this.appointment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.textSecondary.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(appointment.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(
                '${DateFormat('MMM d').format(appointment.date)} • ${appointment.timeSlot}',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              Text(
                'Status: ${appointment.status.name.toUpperCase()}',
                style: TextStyle(
                  color: _getStatusColor(appointment.status),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (appointment.status != AppointmentStatus.completed)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
              onPressed: () {
                _showDeleteConfirm(context, ref);
              },
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Appointment?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              await ref.read(appointmentsProvider.notifier).deleteAppointment(appointment.appointmentId);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Deleted appointment for ${appointment.name}'), backgroundColor: AppTheme.error),
                );
              }
            },
            child: const Text('DELETE', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled: return AppTheme.textSecondary;
      case AppointmentStatus.inProgress: return AppTheme.accent;
      case AppointmentStatus.completed: return AppTheme.success;
      case AppointmentStatus.cancelled: return AppTheme.error;
    }
  }
}
