class TimeSlot {
  final String slot;
  final int maxCapacity;
  final int bookedCount;

  TimeSlot({
    required this.slot,
    this.maxCapacity = 3,
    this.bookedCount = 0,
  });

  bool get isAvailable => bookedCount < maxCapacity;

  TimeSlot copyWith({
    String? slot,
    int? maxCapacity,
    int? bookedCount,
  }) {
    return TimeSlot(
      slot: slot ?? this.slot,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      bookedCount: bookedCount ?? this.bookedCount,
    );
  }
}
