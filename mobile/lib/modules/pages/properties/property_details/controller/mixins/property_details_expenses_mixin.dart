part of '../property_details_bloc.dart';

mixin PropertyDetailsExpensesMixin
    on Bloc<PropertyDetailsEvent, PropertyDetailsState> {
  Future<void> loadExpenses(
    PropertyExpensesLoaded event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final id = state.property?.id;
    if (id == null) return;
    final result = await ExpenseApis.list(id);
    result.fold((_) {}, (items) => emit(state.copyWith(expenses: items)));
  }
}
