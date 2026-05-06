import 'package:hive/hive.dart';

part 'queue_state.g.dart';

@HiveType(typeId: 2)
class QueueState extends HiveObject {
  @HiveField(0)
  final int currentToken;

  @HiveField(1)
  final int totalInQueue;

  @HiveField(2)
  final int averageServiceMinutes;

  @HiveField(3)
  final DateTime lastUpdated;

  QueueState({
    this.currentToken = 0,
    this.totalInQueue = 0,
    this.averageServiceMinutes = 15,
    required this.lastUpdated,
  });

  QueueState copyWith({
    int? currentToken,
    int? totalInQueue,
    int? averageServiceMinutes,
    DateTime? lastUpdated,
  }) {
    return QueueState(
      currentToken: currentToken ?? this.currentToken,
      totalInQueue: totalInQueue ?? this.totalInQueue,
      averageServiceMinutes: averageServiceMinutes ?? this.averageServiceMinutes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
