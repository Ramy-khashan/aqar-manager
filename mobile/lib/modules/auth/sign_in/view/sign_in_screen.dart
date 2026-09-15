import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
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
        return Scaffold(
          body: SafeArea(
            child: Form(
              key: bloc.formKey,
              autovalidateMode: state.autoValidate,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 24),
                  const Icon(Icons.apartment_rounded, size: 72, color: AppColors.primary)
                      .animate()
                      .fadeIn()
                      .scale(begin: const Offset(0.8, 0.8)),
                  const SizedBox(height: 16),
                  Text(
                    'login'.tr(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ).animate().fadeIn().slideX(begin: 0.05),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: bloc.emailController,
                    label: 'email'.tr(),
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: bloc.passwordController,
                    label: 'password'.tr(),
                    obscure: true,
                    validator: Validators.requiredField,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => RouterHandler.navigate(
                        context,
                        AppRouterKeys.forgetPassword,
                      ),
                      child: Text('forgot_password'.tr()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'login'.tr(),
                    loading: state.status == RequestStatus.loading,
                    onPressed: () => bloc.add(const SignInSubmitted()),
                  ),
                  TextButton(
                    onPressed: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.signUp,
                    ),
                    child: Text('create_account'.tr()),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
