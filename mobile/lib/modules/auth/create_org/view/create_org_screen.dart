import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/responsive.dart';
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
        return AuthScaffold(
          title: 'create_org'.tr(),
          subtitle: 'welcome_org'.tr(),
          child: Form(
            key: bloc.formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: bloc.nameController,
                  label: 'org_name'.tr(),
                  validator: Validators.requiredField,
                ),
                SizedBox(height: 20.height),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const CreateOrgSubmitted()),
                ),
                SizedBox(height: 12.height),
                AppButton(
                  label: 'have_invite'.tr(),
                  outlined: true,
                  onPressed: () => RouterHandler.navigate(
                    context,
                    AppRouterKeys.acceptInvite,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
