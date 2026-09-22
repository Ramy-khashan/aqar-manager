import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/session_service.dart';
import '../controller/team_bloc.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canInvite = sl<SessionService>().canInvite;
    return Scaffold(
      floatingActionButton: canInvite
          ? FloatingActionButton(
              onPressed: () => RouterHandler.navigate(context, AppRouterKeys.inviteMember),
              child: const Icon(Icons.person_add_alt_1),
            ).animate().scale()
          : null,
      body: BlocBuilder<TeamBloc, TeamState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading) return const AppLoader();
          if (state.members.isEmpty) {
            return AppEmpty(
              actionLabel: canInvite ? 'invite_member'.tr() : null,
              onAction: canInvite
                  ? () => RouterHandler.navigate(context, AppRouterKeys.inviteMember)
                  : null,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => TeamBloc.get(context).add(const TeamLoaded()),
            child: ListView.builder(
              padding: context.responsivePadding,
              itemCount: state.members.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'team'.tr(),
                      style: TextStyle(
                        color: AppColors.isDark(context) ? AppColors.gold : AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: context.responsiveFontScale(22),
                      ),
                    ),
                  );
                }
                final m = state.members[i - 1];
                return FadeSlide(
                  index: i,
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                      title: Text(m.fullName ?? m.email ?? ''),
                      subtitle: Text('${'role_${m.role}'.tr()} • ${m.status}'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
