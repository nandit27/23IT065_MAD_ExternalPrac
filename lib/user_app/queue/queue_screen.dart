import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/appointments_provider.dart';
import '../../core/providers/queue_provider.dart';
import '../../core/models/appointment.dart';
import 'dart:async';
import 'dart:math' as math;

class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentsProvider);
    final queueState = ref.watch(queueProvider);

    final activeAppointment = appointments.where((a) => 
      a.status == AppointmentStatus.scheduled || 
      a.status == AppointmentStatus.inProgress
    ).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (activeAppointment.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.hourglass_empty_rounded, size: 60, color: Theme.of(context).colorScheme.primary),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 2.seconds),
              const SizedBox(height: 32),
              Text('No Active Queue', style: Theme.of(context).textTheme.displayMedium)
                  .animate().fadeIn().slideY(begin: 0.2, end: 0),
              const SizedBox(height: 12),
              Text('Your active bookings will appear here.', style: Theme.of(context).textTheme.bodyMedium)
                  .animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 40),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => context.go('/booking'),
                  child: const Text('BOOK NOW'),
                ),
              ).animate().fadeIn(delay: 400.ms).scale(),
            ],
          ),
        ),
      );
    }

    final currentAppt = activeAppointment.first;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Live Status'),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Main Token Display
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'YOUR POSITION',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${currentAppt.queuePosition}',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 96,
                          fontWeight: FontWeight.w800,
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true))
                        .shimmer(duration: 3.seconds, color: AppTheme.accent.withOpacity(0.3)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          currentAppt.appointmentId,
                          style: const TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1),
                        ),
                     ),
                   ],
                 ),
               ).animate().fadeIn().scale(duration: 400.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 32),
                
                // Now Serving Section
                Text('Real-time Progress', style: Theme.of(context).textTheme.headlineMedium)
                    .animate().fadeIn(delay: 200.ms).slideX(),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('NOW SERVING', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: AppTheme.accent)),
                              Text('#${queueState.currentToken}', style: Theme.of(context).textTheme.displayMedium),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.trending_up_rounded, color: AppTheme.accent)
                                .animate(onPlay: (c) => c.repeat())
                                .moveY(begin: 2, end: -2, duration: 1.seconds, curve: Curves.easeInOut)
                                .then()
                                .moveY(begin: -2, end: 2, duration: 1.seconds, curve: Curves.easeInOut),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: queueState.currentToken / math.max(1, currentAppt.queuePosition),
                          backgroundColor: AppTheme.accent.withOpacity(0.1),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
                          minHeight: 12,
                        ),
                      ).animate().shimmer(delay: 1.seconds, duration: 2.seconds),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                
                // Info Cards Grid
                Row(
                  children: [
                    _infoCard(
                      context,
                      'Ahead of You',
                      '${math.max(0, currentAppt.queuePosition - queueState.currentToken)}',
                      Icons.people_alt_outlined,
                      AppTheme.warning,
                    ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2, end: 0),
                    const SizedBox(width: 16),
                    _infoCard(
                      context,
                      'Wait Time',
                      '~${currentAppt.estimatedWaitMinutes}m',
                      Icons.timer_outlined,
                      AppTheme.accent,
                    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.2, end: 0),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Details Section
                Text('Booking Details', style: Theme.of(context).textTheme.headlineMedium)
                    .animate().fadeIn(delay: 600.ms),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      _detailRow(Icons.settings_outlined, 'Service', currentAppt.serviceType),
                      const Divider(height: 32),
                      _detailRow(Icons.calendar_today_outlined, 'Date', DateFormat('MMM d, yyyy').format(currentAppt.date)),
                      const Divider(height: 32),
                      _detailRow(Icons.access_time_rounded, 'Time Slot', currentAppt.timeSlot),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 40),
                
                // Cancel Button
                TextButton.icon(
                  onPressed: () => _showCancelDialog(context, currentAppt.appointmentId),
                  icon: const Icon(Icons.cancel_outlined, color: AppTheme.error),
                  label: const Text('CANCEL APPOINTMENT', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w700)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                ).animate().fadeIn(delay: 800.ms),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 16),
            Text(value, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 24)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontWeight: FontWeight.w500)),
            Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
          ],
        ),
      ],
    );
  }

  void _showCancelDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment?'),
        content: const Text('This action cannot be undone and you will lose your queue position.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('KEEP IT'),
          ),
          TextButton(
            onPressed: () {
              ref.read(appointmentsProvider.notifier).updateAppointmentStatus(id, AppointmentStatus.cancelled);
              Navigator.pop(context);
            },
            child: const Text('CANCEL', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}
