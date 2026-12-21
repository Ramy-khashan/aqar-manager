part of 'add_property_bloc.dart';

class AddPropertyState extends Equatable {
  const AddPropertyState({
    this.status = RequestStatus.init,
    this.autoValidate = AutovalidateMode.disabled,
    this.type = 'apartment',
    this.template = 'residential_apartment',
    this.errorMsg,
  });

  final RequestStatus status;
  final AutovalidateMode autoValidate;
  final String type;
  final String? template;
  final String? errorMsg;

  AddPropertyState copyWith({
    RequestStatus? status,
    AutovalidateMode? autoValidate,
    String? type,
    String? template,
    String? errorMsg,
  }) {
    return AddPropertyState(
      status: status ?? this.status,
      autoValidate: autoValidate ?? this.autoValidate,
      type: type ?? this.type,
      template: template ?? this.template,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, autoValidate, type, template, errorMsg];
}
