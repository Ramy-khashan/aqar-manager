import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/responsive.dart';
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
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        } else if (state.status == RequestStatus.success) {
          AppToast('reset_sent'.tr(), state: ToastStates.success);
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = ForgetPasswordBloc.get(context);
        return AuthScaffold(
          title: 'forgot_password'.tr(),
          subtitle: 'reset_hint'.tr(),
          showBack: true,
          child: Form(
            key: bloc.formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: bloc.emailController,
                  label: 'email'.tr(),
                  validator: Validators.email,
                ),
                SizedBox(height: 20.height),
                AppButton(
                  label: 'send_link'.tr(),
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
