part of 'notification_bloc.dart';

class NotificationState extends Equatable {
  const NotificationState({
    this.status = RequestStatus.init,
    this.items = const [],
    this.errorMsg,
  });
  final RequestStatus status;
  final List<NotificationModel> items;
  final String? errorMsg;
  NotificationState copyWith({
    RequestStatus? status,
    List<NotificationModel>? items,
    String? errorMsg,
  }) {
    return NotificationState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMsg: errorMsg,
    );
  }
  @override
  List<Object?> get props => [status, items, errorMsg];
}
