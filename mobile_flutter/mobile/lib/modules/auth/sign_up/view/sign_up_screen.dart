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
import '../controller/sign_up_bloc.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpBloc, SignUpState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) {
          if (state.errorMsg == 'signup_confirm_email' ||
              state.errorMsg == 'signup_created_login') {
            AppToast(
              (state.errorMsg ?? 'signup_confirm_email').tr(),
              state: ToastStates.info,
            );
            RouterHandler.navigate(
              context,
              AppRouterKeys.signIn,
              routerType: RouterType.goName,
            );
            return;
          }
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        } else if (state.status == RequestStatus.success) {
          AppToast('signup_success'.tr(), state: ToastStates.success);
          RouterHandler.navigate(
            context,
            AppRouterKeys.createOrg,
            routerType: RouterType.goName,
          );
        }
      },
      builder: (context, state) {
        final bloc = SignUpBloc.get(context);
        return AuthScaffold(
          title: 'register'.tr(),
          subtitle: 'create_account'.tr(),
          showBack: true,
          footer: TextButton(
            onPressed: () => RouterHandler.navigate(
              context,
              AppRouterKeys.signIn,
              routerType: RouterType.goName,
            ),
            child: Text(
              'already_have_account'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          child: Form(
            key: bloc.formKey,
            autovalidateMode: state.autoValidate,
            child: Column(
              children: [
                AppTextField(
                  controller: bloc.nameController,
                  label: 'full_name'.tr(),
                  validator: Validators.requiredField,
                  prefixIcon: PhosphorIconsRegular.user,
                ),
                SizedBox(height: 12.height),
                AppTextField(
                  controller: bloc.emailController,
                  label: 'email'.tr(),
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: PhosphorIconsRegular.envelopeSimple,
                ),
                SizedBox(height: 12.height),
                AppTextField(
                  controller: bloc.phoneController,
                  label: 'phone'.tr(),
                  keyboardType: TextInputType.phone,
                  prefixIcon: PhosphorIconsRegular.phone,
                ),
                SizedBox(height: 12.height),
                AppTextField(
                  controller: bloc.passwordController,
                  label: 'password'.tr(),
                  obscure: true,
                  validator: Validators.password,
                  prefixIcon: PhosphorIconsRegular.lock,
                ),
                SizedBox(height: 12.height),
                AppTextField(
                  controller: bloc.confirmController,
                  label: 'confirm_password'.tr(),
                  obscure: true,
                  validator: (v) => Validators.passwordMatch(v, bloc.passwordController.text),
                  prefixIcon: PhosphorIconsRegular.lock,
                ),
                SizedBox(height: 20.height),
                AppButton(
                  label: 'create_account'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const SignUpSubmitted()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
