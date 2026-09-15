part of 'statistics_bloc.dart';

class StatisticsState extends Equatable {
  const StatisticsState({
    this.status = RequestStatus.init,
    this.data = const {},
    this.errorMsg,
  });
  final RequestStatus status;
  final Map<String, dynamic> data;
  final String? errorMsg;
  StatisticsState copyWith({
    RequestStatus? status,
    Map<String, dynamic>? data,
    String? errorMsg,
  }) {
    return StatisticsState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMsg: errorMsg,
    );
  }
  @override
  List<Object?> get props => [status, data, errorMsg];
}
