import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../../../core/utils/functions/validate.dart';
import '../../../../common/navbar/controller/navbar_refresh.dart';
import '../controller/add_stage_bloc.dart';

class AddStageScreen extends StatelessWidget {
  const AddStageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddStageBloc, AddStageState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          NavbarRefresh.reloadProperty();
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = AddStageBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('add_stage'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.nameController, label: 'stages'.tr(), validator: Validators.requiredField),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.minController, label: 'budget_min'.tr(), keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.maxController, label: 'budget_max'.tr(), keyboardType: TextInputType.number),
                ListTile(
                  title: Text('deadline'.tr()),
                  subtitle: Text(state.deadline?.toIso8601String().split('T').first ?? '-'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      initialDate: DateTime.now(),
                    );
                    if (picked != null) {
                      bloc.add(AddStageDateChanged(picked));
                    }
                  },
                ),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const AddStageSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
