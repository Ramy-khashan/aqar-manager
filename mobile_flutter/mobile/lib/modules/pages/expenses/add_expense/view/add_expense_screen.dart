import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../../../core/utils/functions/validate.dart';
import '../../../../common/navbar/controller/navbar_refresh.dart';
import '../controller/add_expense_bloc.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddExpenseBloc, AddExpenseState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          AppToast('pending_sync'.tr(), state: ToastStates.info);
          NavbarRefresh.reloadProperty();
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = AddExpenseBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('add_expense'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.titleController, label: 'expense_title'.tr(), validator: Validators.requiredField),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.amountController, label: 'amount'.tr(), keyboardType: TextInputType.number, validator: Validators.requiredField),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.notesController, label: 'notes'.tr(), maxLines: 3),
                const SizedBox(height: 12),
                AppPickerField(
                  title: 'date'.tr(),
                  icon: PhosphorIconsRegular.calendarBlank,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                      initialDate: state.date,
                    );
                    if (picked != null) bloc.add(AddExpenseDateChanged(picked));
                  },
                  child: Text(
                    state.date.toIso8601String().split('T').first,
                    style: TextStyle(
                      color: AppColors.fieldText(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => bloc.add(const AddExpenseReceiptPicked()),
                  icon: const Icon(PhosphorIconsRegular.image),
                  label: Text(state.receiptPath == null ? 'receipt'.tr() : 'receipt_added'.tr()),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const AddExpenseSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
