part of 'add_property_bloc.dart';

abstract class AddPropertyEvent extends Equatable {
  const AddPropertyEvent();
  @override
  List<Object?> get props => [];
}

class AddPropertyTypeChanged extends AddPropertyEvent {
  const AddPropertyTypeChanged(this.type);
  final String type;
  @override
  List<Object?> get props => [type];
}

class AddPropertyTemplateChanged extends AddPropertyEvent {
  const AddPropertyTemplateChanged(this.template);
  final String? template;
  @override
  List<Object?> get props => [template];
}

class AddPropertySubmitted extends AddPropertyEvent {
  const AddPropertySubmitted();
}
