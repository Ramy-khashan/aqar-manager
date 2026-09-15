import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/common_fun.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/validate.dart';
import '../../../pages/team/controller/team_bloc.dart';

class AcceptInviteScreen extends StatelessWidget {
  const AcceptInviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamBloc, TeamState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) {
          AppToast(state.errorMsg?.tr() ?? state.errorMsg);
        }
        if (state.status == RequestStatus.success &&
            TeamBloc.get(context).tokenController.text.isNotEmpty) {
          AppToast('invite_accepted'.tr(), state: ToastStates.success);
          RouterHandler.pop(context);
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
                AppTextField(
                  controller: bloc.tokenController,
                  label: 'invite_token'.tr(),
                  validator: Validators.requiredField,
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
