part of 'add_expense_bloc.dart';

class AddExpenseState extends Equatable {
  const AddExpenseState({
    required this.date,
    this.status = RequestStatus.init,
    this.receiptPath,
    this.errorMsg,
  });
  final RequestStatus status;
  final DateTime date;
  final String? receiptPath;
  final String? errorMsg;

  AddExpenseState copyWith({
    RequestStatus? status,
    DateTime? date,
    String? receiptPath,
    String? errorMsg,
  }) {
    return AddExpenseState(
      status: status ?? this.status,
      date: date ?? this.date,
      receiptPath: receiptPath ?? this.receiptPath,
      errorMsg: errorMsg,
    );
  }

  @override
  List<Object?> get props => [status, date, receiptPath, errorMsg];
}
