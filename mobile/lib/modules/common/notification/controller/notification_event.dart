part of 'notification_bloc.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class NotificationLoaded extends NotificationEvent {
  const NotificationLoaded();
}

class NotificationMarkAllRead extends NotificationEvent {
  const NotificationMarkAllRead();
}

class NotificationOpened extends NotificationEvent {
  const NotificationOpened(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
