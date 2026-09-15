import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/storage/local_db.dart';
import '../../../../../core/sync/sync_service.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/service_locator.dart';

part 'add_expense_event.dart';
part 'add_expense_state.dart';

class AddExpenseBloc extends Bloc<AddExpenseEvent, AddExpenseState> {
  AddExpenseBloc({required this.stageId, required this.propertyId})
      : super(AddExpenseState(date: DateTime.now())) {
    on<AddExpenseDateChanged>((e, emit) => emit(state.copyWith(date: e.date)));
    on<AddExpenseReceiptPicked>(_onPick);
    on<AddExpenseSubmitted>(_onSubmit);
  }

  final String stageId;
  final String propertyId;
  static AddExpenseBloc get(BuildContext context) => context.read<AddExpenseBloc>();
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  Future<void> _onPick(
    AddExpenseReceiptPicked event,
    Emitter<AddExpenseState> emit,
  ) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null) emit(state.copyWith(receiptPath: file.path));
  }

  Future<void> _onSubmit(
    AddExpenseSubmitted event,
    Emitter<AddExpenseState> emit,
  ) async {
    if (!formKey.currentState!.validate()) return;
    final amount = double.tryParse(amountController.text) ?? 0;
    if (amount <= 0) {
      emit(state.copyWith(status: RequestStatus.failed, errorMsg: 'validation_required'));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    final clientId = const Uuid().v4();
    final payload = {
      'title': titleController.text.trim(),
      'amount': amount,
      'currency': 'EGP',
      'date': state.date.toIso8601String().split('T').first,
      'notes': notesController.text.trim(),
      'stageId': stageId,
      'propertyId': propertyId,
      'clientId': clientId,
      'receiptLocalPath': state.receiptPath,
    };
    await sl<LocalDb>().expenses.put(clientId, {...payload, 'pendingSync': true});
    await sl<SyncService>().enqueue(
      entityType: 'expense',
      operation: 'create',
      payload: payload,
      clientId: clientId,
    );
    emit(state.copyWith(status: RequestStatus.success));
  }

  @override
  Future<void> close() {
    titleController.dispose();
    amountController.dispose();
    notesController.dispose();
    return super.close();
  }
}
