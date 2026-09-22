part of 'home_bloc.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = RequestStatus.init,
    this.properties = const [],
    this.stats = const {},
    this.errorMsg,
  });

  final RequestStatus status;
  final List<PropertyModel> properties;
  final Map<String, dynamic> stats;
  final String? errorMsg;

  int get inProgress =>
      properties.where((p) => p.status == 'in_progress').length;
  int get completed => properties.where((p) => p.status == 'completed').length;
  int get overdue => properties
      .where((p) => p.completionPercentage < 100 && p.status == 'delayed')
      .length;

  num get avgCompletion {
    if (properties.isEmpty) return 0;
    final sum = properties.fold<num>(0, (s, p) => s + p.completionPercentage);
    return sum / properties.length;
  }

  num get spent => stats['totalActualExpense'] as num? ?? 0;
  num get plannedMax =>
      (stats['totalPlannedBudget'] is Map
          ? (stats['totalPlannedBudget'] as Map)['max']
          : null) as num? ??
      0;

  List<(PropertyModel, StageModel)> get delayedStages {
    final today = DateTime.now();
    final items = <(PropertyModel, StageModel)>[];
    for (final p in properties) {
      for (final s in p.stages) {
        if (s.status == 'completed' || s.deadline == null) continue;
        if (s.deadline!.isBefore(DateTime(today.year, today.month, today.day))) {
          items.add((p, s));
        }
      }
    }
    items.sort((a, b) => a.$2.deadline!.compareTo(b.$2.deadline!));
    return items;
  }

  (PropertyModel, StageModel)? get nextDeadline {
    (PropertyModel, StageModel)? best;
    for (final p in properties) {
      for (final s in p.stages) {
        if (s.status == 'completed' || s.deadline == null) continue;
        if (best == null || s.deadline!.isBefore(best.$2.deadline!)) {
          best = (p, s);
        }
      }
    }
    return best;
  }

  HomeState copyWith({
    RequestStatus? status,
    List<PropertyModel>? properties,
    Map<String, dynamic>? stats,
    String? errorMsg,
  }) {
    return HomeState(
      status: status ?? this.status,
      properties: properties ?? this.properties,
      stats: stats ?? this.stats,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, properties, stats, errorMsg];
}
