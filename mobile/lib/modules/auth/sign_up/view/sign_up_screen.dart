import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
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
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        } else if (state.status == RequestStatus.success) {
          RouterHandler.navigate(
            context,
            AppRouterKeys.createOrg,
            routerType: RouterType.goName,
          );
        }
      },
      builder: (context, state) {
        final bloc = SignUpBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('register'.tr())),
          body: Form(
            key: bloc.formKey,
            autovalidateMode: state.autoValidate,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.nameController, label: 'full_name'.tr(), validator: Validators.requiredField),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.emailController, label: 'email'.tr(), validator: Validators.email, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.phoneController, label: 'phone'.tr(), keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.passwordController, label: 'password'.tr(), obscure: true, validator: Validators.password),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.confirmController, label: 'confirm_password'.tr(), obscure: true, validator: Validators.requiredField),
                const SizedBox(height: 24),
                AppButton(
                  label: 'create_account'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const SignUpSubmitted()),
                ),
                TextButton(
                  onPressed: () => RouterHandler.navigate(context, AppRouterKeys.signIn, routerType: RouterType.goName),
                  child: Text('already_have_account'.tr()),
                ),
              ].animate(interval: 40.ms).fadeIn().slideY(begin: 0.05),
            ),
          ),
        );
      },
    );
  }
}
