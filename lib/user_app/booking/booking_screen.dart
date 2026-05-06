import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/appointments_provider.dart';
import '../../core/providers/queue_provider.dart';
import '../../core/models/appointment.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedService = 'Consultation';
  DateTime _selectedDate = DateTime.now();
  String? _selectedSlot;

  final List<String> _services = [
    'Consultation',
    'Haircut',
    'Document Pickup',
    'General Service',
    'Other'
  ];

  final List<String> _timeSlots = [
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

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submitBooking() async {
    if (_formKey.currentState!.validate() && _selectedSlot != null) {
      final appointments = ref.read(appointmentsProvider);
      final queueState = ref.read(queueProvider);
      
      final queuePosition = appointments.where((a) => 
        a.date.year == _selectedDate.year && 
        a.date.month == _selectedDate.month && 
        a.date.day == _selectedDate.day &&
        a.status != AppointmentStatus.cancelled
      ).length + 1;

      final estimatedWait = (queuePosition - queueState.currentToken) * queueState.averageServiceMinutes;

      final newAppointment = Appointment(
        appointmentId: generateAppointmentId(),
        name: _nameController.text,
        serviceType: _selectedService,
        date: _selectedDate,
        timeSlot: _selectedSlot!,
        queuePosition: queuePosition,
        estimatedWaitMinutes: math.max(0, estimatedWait),
        createdAt: DateTime.now(),
      );

      final success = await ref.read(appointmentsProvider.notifier).addAppointment(newAppointment);
      
      if (mounted) {
        if (success) {
          _showSuccessSheet(newAppointment);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This slot is full or invalid. Please pick another.'),
              backgroundColor: AppTheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a time slot'),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSuccessSheet(Appointment appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppTheme.success, size: 48)
                  .animate()
                   .scale(duration: 600.ms, curve: Curves.elasticOut)
                   .rotate(begin: -0.5, end: 0),
             ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text('Booking Confirmed!', style: Theme.of(context).textTheme.displayMedium)
                .animate()
                .fadeIn(delay: 200.ms)
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 8),
            Text('Your Token Number', style: Theme.of(context).textTheme.bodyLarge)
                .animate()
                .fadeIn(delay: 300.ms),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '#${appointment.queuePosition}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 1.seconds),
            ).animate().fadeIn(delay: 400.ms).scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 32),
            _summaryRow('Name', appointment.name).animate().fadeIn(delay: 500.ms).slideX(),
            _summaryRow('Service', appointment.serviceType).animate().fadeIn(delay: 600.ms).slideX(),
            _summaryRow('Time', appointment.timeSlot).animate().fadeIn(delay: 700.ms).slideX(),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('DONE'),
            ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Book Appointment'),
            floating: true,
            pinned: true,
            expandedHeight: 140,
            backgroundColor: AppTheme.background,
            actions: [
              IconButton(
                icon: const Icon(Icons.admin_panel_settings_rounded, color: AppTheme.textSecondary),
                onPressed: () => context.push('/admin'),
                tooltip: 'Admin Access',
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('General Info', style: Theme.of(context).textTheme.headlineMedium)
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: -0.2, end: 0),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Your Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Name is required';
                        return null;
                      },
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedService,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _services.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setState(() => _selectedService = v!),
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (date != null) setState(() => _selectedDate = date);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(DateFormat('EEEE, MMM d, yyyy').format(_selectedDate)),
                      ),
                    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Select Time Slot', style: Theme.of(context).textTheme.headlineMedium),
                        Text(
                          'Max 3 per slot',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.accent),
                        ),
                      ],
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 20),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _timeSlots.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final slot = _timeSlots[index];
                        final isAvailable = ref.read(appointmentsProvider.notifier).isSlotAvailable(_selectedDate, slot);
                        final isSelected = _selectedSlot == slot;

                        return InkWell(
                          onTap: isAvailable ? () => setState(() => _selectedSlot = slot) : null,
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? AppTheme.primary 
                                  : (isAvailable ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.surface.withOpacity(0.5)),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected 
                                    ? AppTheme.primary 
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                              ),
                              boxShadow: isSelected ? [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ] : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  color: isSelected ? Colors.white : (isAvailable ? AppTheme.accent : Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  slot,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : (isAvailable ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    decoration: isAvailable ? null : TextDecoration.lineThrough,
                                  ),
                                ),
                                const Spacer(),
                                if (!isAvailable)
                                  const Text('FULL', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w800, fontSize: 12)),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: (500 + (index * 50)).ms, duration: 400.ms).slideX(begin: 0.1, end: 0);
                      },
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: _submitBooking,
                      child: const Text('CONFIRM BOOKING'),
                    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
