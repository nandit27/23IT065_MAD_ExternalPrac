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

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPinDialog();
    });
  }

  void _showPinDialog() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 40),
            Text('Admin Access', style: Theme.of(context).textTheme.displayMedium)
                .animate().fadeIn().scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 12),
            Text('Security verification required', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 48),
            SizedBox(
              width: 240,
              child: TextField(
                controller: controller,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 40, letterSpacing: 20, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.background,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
                onChanged: (value) {
                  if (value == '1234') {
                    setState(() => _isAuthenticated = true);
                    Navigator.pop(context);
                  } else if (value.length == 4) {
                    controller.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid PIN'), backgroundColor: AppTheme.error),
                    );
                  }
                },
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/booking');
              },
              child: Text('CANCEL', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) return Scaffold(backgroundColor: Theme.of(context).colorScheme.background);

    final appointments = ref.watch(appointmentsProvider);
    final queueState = ref.watch(queueProvider);
    final todayAppts = appointments.where((a) => 
      a.date.year == DateTime.now().year && 
      a.date.month == DateTime.now().month && 
      a.date.day == DateTime.now().day
    ).toList()..sort((a, b) => a.queuePosition.compareTo(b.queuePosition));

    final totalToday = todayAppts.length;
    final inQueue = todayAppts.where((a) => a.status == AppointmentStatus.scheduled || a.status == AppointmentStatus.inProgress).length;
    final completed = todayAppts.where((a) => a.status == AppointmentStatus.completed).length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Command Center'),
            actions: [
              IconButton(
                icon: const Icon(Icons.power_settings_new_rounded, color: AppTheme.error),
                onPressed: () => context.go('/booking'),
              ),
              const SizedBox(width: 16),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick Metrics
                Row(
                  children: [
                    _adminMetricCard(context, 'TOTAL', '$totalToday', AppTheme.primary)
                        .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(width: 12),
                    _adminMetricCard(context, 'ACTIVE', '$inQueue', AppTheme.accent)
                        .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(width: 12),
                    _adminMetricCard(context, 'DONE', '$completed', AppTheme.success)
                        .animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Queue Control Panel
                Text('Queue Control', style: Theme.of(context).textTheme.headlineMedium)
                    .animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(color: AppTheme.primary.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'CURRENT TOKEN',
                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 2),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '#${queueState.currentToken}',
                        style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w800),
                      ).animate(key: ValueKey(queueState.currentToken)).scale(duration: 400.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final currentToken = queueState.currentToken;
                                final nextToken = currentToken + 1;
                                
                                // Check if there's an appointment for the current token that needs to be completed
                                final currentAppt = todayAppts.where((a) => 
                                  a.queuePosition == currentToken && 
                                  (a.status == AppointmentStatus.scheduled || a.status == AppointmentStatus.inProgress)
                                ).firstOrNull;

                                if (currentAppt != null) {
                                  await ref.read(appointmentsProvider.notifier).updateAppointmentStatus(
                                    currentAppt.appointmentId, 
                                    AppointmentStatus.completed
                                  );
                                }

                                // Check if there are any appointments left for today
                                final hasMore = todayAppts.any((a) => 
                                  a.queuePosition >= nextToken && 
                                  a.status != AppointmentStatus.cancelled
                                );

                                if (hasMore) {
                                  await ref.read(queueProvider.notifier).nextToken();
                                  
                                  // Automatically mark the next one as in progress
                                  final nextAppt = todayAppts.where((a) => 
                                    a.queuePosition == nextToken && 
                                    a.status == AppointmentStatus.scheduled
                                  ).firstOrNull;
                                  
                                  if (nextAppt != null) {
                                    await ref.read(appointmentsProvider.notifier).updateAppointmentStatus(
                                      nextAppt.appointmentId, 
                                      AppointmentStatus.inProgress
                                    );
                                  }
                                } else {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('No more appointments for today!'),
                                        backgroundColor: AppTheme.warning,
                                      ),
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accent,
                                foregroundColor: AppTheme.primary,
                                minimumSize: const Size(0, 64),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('NEXT TOKEN'),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).scale(duration: 400.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 40),
                
                // Appointments List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Today's Schedule", style: Theme.of(context).textTheme.headlineMedium),
                    TextButton(
                      onPressed: () => context.push('/admin/appointments'),
                      child: const Text('View All'),
                    ),
                  ],
                ).animate().fadeIn(delay: 600.ms),
                const SizedBox(height: 16),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final appt = todayAppts[index];
                  return _AdminAppointmentCard(
                    key: ValueKey(appt.appointmentId),
                    appointment: appt,
                  ).animate().fadeIn(delay: (700 + (index * 50)).ms).slideX(begin: 0.1, end: 0);
                },
                childCount: todayAppts.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _adminMetricCard(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

class _AdminAppointmentCard extends ConsumerWidget {
  final Appointment appointment;

  const _AdminAppointmentCard({super.key, required this.appointment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = _getStatusColor(appointment.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    '#${appointment.queuePosition}',
                    style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appointment.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(appointment.serviceType, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
                  ],
                ),
              ),
              _statusBadge(appointment.status, statusColor),
            ],
          ),
          if (appointment.status == AppointmentStatus.scheduled || appointment.status == AppointmentStatus.inProgress) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                if (appointment.status == AppointmentStatus.inProgress)
                  _adminAction(context, Icons.check_rounded, 'DONE', AppTheme.success, () async {
                    await ref.read(appointmentsProvider.notifier).updateAppointmentStatus(appointment.appointmentId, AppointmentStatus.completed);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Marked ${appointment.name} as Completed'), backgroundColor: AppTheme.success),
                      );
                    }
                  }),
                if (appointment.status == AppointmentStatus.scheduled) ...[
                  _adminAction(context, Icons.play_arrow_rounded, 'START', AppTheme.accent, () async {
                    await ref.read(appointmentsProvider.notifier).updateAppointmentStatus(appointment.appointmentId, AppointmentStatus.inProgress);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Started ${appointment.name}'), backgroundColor: AppTheme.accent),
                      );
                    }
                  }),
                  const SizedBox(width: 8),
                  _adminAction(context, Icons.calendar_month_rounded, 'RESCHED', AppTheme.warning, () {
                    _showRescheduleDialog(context, ref, appointment);
                  }),
                ],
                const SizedBox(width: 8),
                _adminAction(context, Icons.close_rounded, 'CANCEL', AppTheme.error, () async {
                  await ref.read(appointmentsProvider.notifier).updateAppointmentStatus(appointment.appointmentId, AppointmentStatus.cancelled);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Cancelled ${appointment.name}'), backgroundColor: AppTheme.error),
                    );
                  }
                }),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showRescheduleDialog(BuildContext context, WidgetRef ref, Appointment appointment) async {
    DateTime selectedDate = appointment.date;
    String selectedSlot = appointment.timeSlot;

    final List<String> timeSlots = [
      '09:00 AM - 09:30 AM',
      '09:30 AM - 10:00 AM',
      '10:00 AM - 10:30 AM',
      '10:30 AM - 11:00 AM',
      '11:00 AM - 11:30 AM',
      '11:30 AM - 12:00 PM',
      '01:00 PM - 01:30 PM',
      '01:30 PM - 02:00 PM',
      '02:00 PM - 02:30 PM',
      '02:30 PM - 03:00 PM',
      '03:00 PM - 03:30 PM',
      '03:30 PM - 04:00 PM',
      '04:00 PM - 04:30 PM',
      '04:30 PM - 05:00 PM',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reschedule', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 24),
              ListTile(
                title: Text(DateFormat('EEEE, MMM d, yyyy').format(selectedDate)),
                leading: const Icon(Icons.calendar_today_rounded),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (date != null) setModalState(() => selectedDate = date);
                },
              ),
              const SizedBox(height: 16),
              const Text('Select Time Slot', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: timeSlots.length,
                  itemBuilder: (context, index) {
                    final slot = timeSlots[index];
                    return RadioListTile<String>(
                      title: Text(slot),
                      value: slot,
                      groupValue: selectedSlot,
                      onChanged: (v) => setModalState(() => selectedSlot = v!),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  await ref.read(appointmentsProvider.notifier).rescheduleAppointment(
                    appointment.appointmentId,
                    selectedDate,
                    selectedSlot,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Appointment Rescheduled Successfully'), backgroundColor: AppTheme.success),
                    );
                  }
                },
                child: const Text('CONFIRM CHANGES'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _adminAction(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(AppointmentStatus status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800),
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
