part of 'add_expense_bloc.dart';

abstract class AddExpenseEvent extends Equatable {
  const AddExpenseEvent();
  @override
  List<Object?> get props => [];
}

class AddExpenseDateChanged extends AddExpenseEvent {
  const AddExpenseDateChanged(this.date);
  final DateTime date;
  @override
  List<Object?> get props => [date];
}

class AddExpenseReceiptPicked extends AddExpenseEvent {
  const AddExpenseReceiptPicked();
}

class AddExpenseSubmitted extends AddExpenseEvent {
  const AddExpenseSubmitted();
}
