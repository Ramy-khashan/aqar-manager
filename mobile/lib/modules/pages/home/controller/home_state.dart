part of 'home_bloc.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = RequestStatus.init,
    this.properties = const [],
    this.errorMsg,
  });

  final RequestStatus status;
  final List<PropertyModel> properties;
  final String? errorMsg;

  int get inProgress =>
      properties.where((p) => p.status == 'in_progress').length;
  int get completed => properties.where((p) => p.status == 'completed').length;
  int get overdue => properties
      .where((p) => p.completionPercentage < 100 && p.status == 'delayed')
      .length;

  HomeState copyWith({
    RequestStatus? status,
    List<PropertyModel>? properties,
    String? errorMsg,
  }) {
    return HomeState(
      status: status ?? this.status,
      properties: properties ?? this.properties,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, properties, errorMsg];
}
