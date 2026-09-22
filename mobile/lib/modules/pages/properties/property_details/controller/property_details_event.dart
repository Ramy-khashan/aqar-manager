part of 'property_details_bloc.dart';

abstract class PropertyDetailsEvent extends Equatable {
  const PropertyDetailsEvent();
  @override
  List<Object?> get props => [];
}

class PropertyDetailsLoaded extends PropertyDetailsEvent {
  const PropertyDetailsLoaded();
}

class PropertyDetailsTabChanged extends PropertyDetailsEvent {
  const PropertyDetailsTabChanged(this.tab);
  final int tab;
  @override
  List<Object?> get props => [tab];
}

class PropertyExpensesLoaded extends PropertyDetailsEvent {
  const PropertyExpensesLoaded();
}

class PropertyMembersLoaded extends PropertyDetailsEvent {
  const PropertyMembersLoaded();
}

class PropertyPhotoPicked extends PropertyDetailsEvent {
  const PropertyPhotoPicked();
}

class PropertyFollowUpLoaded extends PropertyDetailsEvent {
  const PropertyFollowUpLoaded();
}

class PropertyNoteTargetChanged extends PropertyDetailsEvent {
  const PropertyNoteTargetChanged({this.stageId, this.expenseId});
  final String? stageId;
  final String? expenseId;
  @override
  List<Object?> get props => [stageId, expenseId];
}

class PropertyFollowUpNoteSubmitted extends PropertyDetailsEvent {
  const PropertyFollowUpNoteSubmitted(this.body);
  final String body;
  @override
  List<Object?> get props => [body];
}
