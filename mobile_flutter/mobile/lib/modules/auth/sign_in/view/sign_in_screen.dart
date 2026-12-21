import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/validate.dart';
import '../controller/sign_in_bloc.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInBloc, SignInState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) {
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        } else if (state.errorMsg == 'confirmation_resent') {
          AppToast('confirmation_resent'.tr(), state: ToastStates.success);
        } else if (state.status == RequestStatus.success) {
          RouterHandler.navigate(
            context,
            state.hasOrg ? AppRouterKeys.navbar : AppRouterKeys.createOrg,
            routerType: RouterType.goName,
          );
        }
      },
      builder: (context, state) {
        final bloc = SignInBloc.get(context);
        return AuthScaffold(
          title: 'login'.tr(),
          subtitle: 'welcome_back'.tr(),
          footer: TextButton(
            onPressed: () => RouterHandler.navigate(context, AppRouterKeys.signUp),
            child: Text(
              'create_account'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          child: Form(
            key: bloc.formKey,
            autovalidateMode: state.autoValidate,
            child: Column(
              children: [
                AppTextField(
                  controller: bloc.emailController,
                  label: 'email'.tr(),
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  prefixIcon: PhosphorIconsRegular.envelopeSimple,
                ),
                SizedBox(height: 12.height),
                AppTextField(
                  controller: bloc.passwordController,
                  label: 'password'.tr(),
                  obscure: true,
                  validator: Validators.requiredField,
                  prefixIcon: PhosphorIconsRegular.lock,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.forgetPassword,
                    ),
                    child: Text(
                      'forgot_password'.tr(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                SizedBox(height: 8.height),
                AppButton(
                  label: 'login'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const SignInSubmitted()),
                ),
                if (state.needsConfirmation) ...[
                  SizedBox(height: 12.height),
                  TextButton(
                    onPressed: state.status == RequestStatus.loading
                        ? null
                        : () => bloc.add(const SignInConfirmationResent()),
                    child: Text(
                      'resend_confirmation'.tr(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
