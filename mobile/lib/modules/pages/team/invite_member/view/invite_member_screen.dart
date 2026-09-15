import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../../../core/utils/functions/validate.dart';
import '../controller/invite_member_bloc.dart';

class InviteMemberScreen extends StatelessWidget {
  const InviteMemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InviteMemberBloc, InviteMemberState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          AppToast('invite_sent'.tr(), state: ToastStates.success);
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = InviteMemberBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('invite_member'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.emailController, label: 'email'.tr(), validator: Validators.email),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: state.role,
                  items: ['SUPERVISOR', 'SPECIALIST']
                      .map((r) => DropdownMenuItem(value: r, child: Text('role_$r'.tr())))
                      .toList(),
                  onChanged: (v) => bloc.add(InviteRoleChanged(v ?? state.role)),
                  decoration: InputDecoration(labelText: 'role'.tr()),
                ),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.specialtyController, label: 'specialty'.tr()),
                const SizedBox(height: 24),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const InviteSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
