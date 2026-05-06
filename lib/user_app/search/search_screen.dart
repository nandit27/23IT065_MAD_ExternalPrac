import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/appointments_provider.dart';
import '../../core/models/appointment.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final statusFilterProvider = StateProvider<AppointmentStatus?>((ref) => null);
final serviceFilterProvider = StateProvider<String?>((ref) => null);

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final statusFilter = ref.watch(statusFilterProvider);
    final serviceFilter = ref.watch(serviceFilterProvider);
    final appointments = ref.watch(appointmentsProvider);

    final filteredList = appointments.where((a) {
      final nameMatch = a.name.toLowerCase().contains(query.toLowerCase()) || 
                       a.appointmentId.toLowerCase().contains(query.toLowerCase());
      final statusMatch = statusFilter == null || a.status == statusFilter;
      final serviceMatch = serviceFilter == null || a.serviceType == serviceFilter;
      return nameMatch && statusMatch && serviceMatch;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Find Bookings'),
            backgroundColor: AppTheme.background,
            floating: true,
            pinned: true,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
                    decoration: InputDecoration(
                      hintText: 'Search name or ID...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(searchQueryProvider.notifier).state = '';
                              },
                            )
                          : null,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 20),
                  
                  // Filters Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: statusFilter?.name.toUpperCase() ?? 'STATUS',
                          isActive: statusFilter != null,
                          onTap: () => _showStatusFilter(context, ref),
                        ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.2, end: 0),
                        const SizedBox(width: 12),
                        _FilterChip(
                          label: serviceFilter ?? 'SERVICE',
                          isActive: serviceFilter != null,
                          onTap: () => _showServiceFilter(context, ref),
                        ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2, end: 0),
                        if (statusFilter != null || serviceFilter != null)
                          IconButton(
                            onPressed: () {
                              ref.read(statusFilterProvider.notifier).state = null;
                              ref.read(serviceFilterProvider.notifier).state = null;
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 20, color: AppTheme.error),
                          ).animate().fadeIn().rotate(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Text(
                    '${filteredList.length} Results Found',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          
          if (filteredList.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_off_rounded, size: 64, color: AppTheme.textSecondary),
                    const SizedBox(height: 16),
                    Text('No matches found', style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final appt = filteredList[index];
                    return _SearchResultCard(
                      key: ValueKey(appt.appointmentId),
                      appointment: appt,
                    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
                  },
                  childCount: filteredList.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  void _showStatusFilter(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filter by Status', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            ...AppointmentStatus.values.map((status) => ListTile(
              title: Text(status.name.toUpperCase()),
              onTap: () {
                ref.read(statusFilterProvider.notifier).state = status;
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showServiceFilter(BuildContext context, WidgetRef ref) {
    final services = ['Consultation', 'Haircut', 'Document Pickup', 'General Service', 'Other'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filter by Service', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            ...services.map((service) => ListTile(
              title: Text(service),
              onTap: () {
                ref.read(serviceFilterProvider.notifier).state = service;
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: isActive ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final Appointment appointment;

  const _SearchResultCard({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.person_outline_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text('${appointment.serviceType} • ID: ${appointment.appointmentId}', 
                     style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
        ],
      ),
    );
  }
}
