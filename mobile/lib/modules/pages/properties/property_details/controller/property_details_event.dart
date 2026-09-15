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
