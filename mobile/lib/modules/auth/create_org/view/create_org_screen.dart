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
import '../controller/create_org_bloc.dart';

class CreateOrgScreen extends StatelessWidget {
  const CreateOrgScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateOrgBloc, CreateOrgState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          RouterHandler.navigate(context, AppRouterKeys.navbar, routerType: RouterType.goName);
        }
      },
      builder: (context, state) {
        final bloc = CreateOrgBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('create_org'.tr())),
          body: Form(
            key: bloc.formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.nameController, label: 'org_name'.tr(), validator: Validators.requiredField),
                const SizedBox(height: 24),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const CreateOrgSubmitted()),
                ),
              ].animate(interval: 50.ms).fadeIn().slideY(begin: 0.04),
            ),
          ),
        );
      },
    );
  }
}
