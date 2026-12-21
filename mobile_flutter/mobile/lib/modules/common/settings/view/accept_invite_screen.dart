import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/repository/apis/auth_apis.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/validate.dart';
import '../../../pages/team/controller/team_bloc.dart';
import '../../navbar/controller/navbar_refresh.dart';

class AcceptInviteScreen extends StatelessWidget {
  const AcceptInviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamBloc, TeamState>(
      listener: (context, state) async {
        if (state.status == RequestStatus.failed) {
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        }
        if (state.status == RequestStatus.success &&
            TeamBloc.get(context).tokenController.text.isNotEmpty) {
          AppToast('invite_accepted'.tr(), state: ToastStates.success);
          await AuthApis.loadOrganization();
          NavbarRefresh.reload();
          if (!context.mounted) return;
          RouterHandler.navigate(
            context,
            AppRouterKeys.navbar,
            routerType: RouterType.goName,
          );
        }
      },
      builder: (context, state) {
        final bloc = TeamBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('accept_invite'.tr())),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'accept_invite_hint'.tr(),
                  style: TextStyle(color: AppColors.mutedText(context)),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: bloc.tokenController,
                  label: 'invite_token'.tr(),
                  validator: Validators.requiredField,
                  prefixIcon: PhosphorIconsRegular.key,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () =>
                      bloc.add(TeamInviteAccepted(bloc.tokenController.text.trim())),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
