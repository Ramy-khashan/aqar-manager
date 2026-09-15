part of 'statistics_bloc.dart';

abstract class StatisticsEvent extends Equatable {
  const StatisticsEvent();
  @override
  List<Object?> get props => [];
}

class StatisticsLoaded extends StatisticsEvent {
  const StatisticsLoaded();
}
