part of 'property_details_bloc.dart';

class PropertyDetailsState extends Equatable {
  const PropertyDetailsState({
    this.status = RequestStatus.init,
    this.tab = 0,
    this.property,
    this.expenses = const [],
    this.members = const [],
    this.errorMsg,
  });

  final RequestStatus status;
  final int tab;
  final PropertyModel? property;
  final List<ExpenseModel> expenses;
  final List<MemberModel> members;
  final String? errorMsg;

  PropertyDetailsState copyWith({
    RequestStatus? status,
    int? tab,
    PropertyModel? property,
    List<ExpenseModel>? expenses,
    List<MemberModel>? members,
    String? errorMsg,
  }) {
    return PropertyDetailsState(
      status: status ?? this.status,
      tab: tab ?? this.tab,
      property: property ?? this.property,
      expenses: expenses ?? this.expenses,
      members: members ?? this.members,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, tab, property, expenses, members, errorMsg];
}
