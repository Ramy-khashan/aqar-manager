import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/validate.dart';
import '../controller/forget_password_bloc.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgetPasswordBloc, ForgetPasswordState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) {
          AppToast(state.errorMsg);
        } else if (state.status == RequestStatus.success) {
          AppToast('reset_sent'.tr(), state: ToastStates.success);
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = ForgetPasswordBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('forgot_password'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(
                  controller: bloc.emailController,
                  label: 'email'.tr(),
                  validator: Validators.email,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'continue'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const ForgetPasswordSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
