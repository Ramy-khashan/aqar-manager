import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../aqar_app.dart';
import '../../modules/auth/create_org/controller/create_org_bloc.dart';
import '../../modules/auth/create_org/view/create_org_screen.dart';
import '../../modules/auth/forget_password/controller/forget_password_bloc.dart';
import '../../modules/auth/forget_password/view/forget_password_screen.dart';
import '../../modules/auth/sign_in/controller/sign_in_bloc.dart';
import '../../modules/auth/sign_in/view/sign_in_screen.dart';
import '../../modules/auth/sign_up/controller/sign_up_bloc.dart';
import '../../modules/auth/sign_up/view/sign_up_screen.dart';
import '../../modules/common/force_update/view/force_update_screen.dart';
import '../../modules/common/force_update/view/maintenance_screen.dart';
import '../../modules/common/language/controller/language_bloc.dart';
import '../../modules/common/language/view/language_screen.dart';
import '../../modules/common/navbar/controller/navbar_bloc.dart';
import '../../modules/common/navbar/view/navbar_screen.dart';
import '../../modules/common/onboarding/view/onboarding_screen.dart';
import '../../modules/common/settings/controller/settings_bloc.dart';
import '../../modules/common/settings/view/accept_invite_screen.dart';
import '../../modules/common/settings/view/sync_status_screen.dart';
import '../../modules/common/splash/view/splash_screen.dart';
import '../../modules/pages/expenses/add_expense/controller/add_expense_bloc.dart';
import '../../modules/pages/expenses/add_expense/view/add_expense_screen.dart';
import '../../modules/pages/properties/add_property/controller/add_property_bloc.dart';
import '../../modules/pages/properties/archive/view/archive_screen.dart';
import '../../modules/pages/properties/add_property/view/add_property_screen.dart';
import '../../modules/pages/properties/property_details/controller/property_details_bloc.dart';
import '../../modules/pages/properties/property_details/view/property_details_screen.dart';
import '../../modules/pages/stages/add_stage/controller/add_stage_bloc.dart';
import '../../modules/pages/stages/add_stage/view/add_stage_screen.dart';
import '../../modules/pages/stages/stage_details/controller/stage_details_bloc.dart';
import '../../modules/pages/stages/stage_details/view/stage_details_screen.dart';
import '../../modules/pages/team/controller/team_bloc.dart';
import '../../modules/pages/team/invite_member/controller/invite_member_bloc.dart';
import '../../modules/pages/team/invite_member/view/invite_member_screen.dart';
import 'app_router_keys.dart';

GoRoute _route(
  String path,
  Widget Function(GoRouterState state) screen, {
  String? param,
}) {
  return GoRoute(
    path: param != null ? '$path/:$param' : path,
    name: path,
    builder: (_, state) => screen(state),
  );
}

final appRouter = GoRouter(
  navigatorKey: AqarApp.navigatorKey,
  initialLocation: AppRouterKeys.splash,
  routes: [
    _route(AppRouterKeys.splash, (_) => const SplashScreen()),
    _route(
      AppRouterKeys.language,
      (_) => BlocProvider(
        create: (_) => LanguageBloc(),
        child: const LanguageScreen(),
      ),
    ),
    _route(AppRouterKeys.onboarding, (_) => const OnboardingScreen()),
    GoRoute(
      path: AppRouterKeys.forceUpdate,
      name: AppRouterKeys.forceUpdate,
      builder: (_, state) {
        final extra = state.extra is Map ? Map<String, dynamic>.from(state.extra as Map) : const <String, dynamic>{};
        return ForceUpdateScreen(
          message: '${extra['message'] ?? ''}',
          link: extra['link']?.toString(),
        );
      },
    ),
    GoRoute(
      path: AppRouterKeys.maintenance,
      name: AppRouterKeys.maintenance,
      builder: (_, state) {
        final extra = state.extra is Map ? Map<String, dynamic>.from(state.extra as Map) : const <String, dynamic>{};
        return MaintenanceScreen(message: '${extra['message'] ?? ''}');
      },
    ),
    _route(
      AppRouterKeys.signIn,
      (_) => BlocProvider(
        create: (_) => SignInBloc(),
        child: const SignInScreen(),
      ),
    ),
    _route(
      AppRouterKeys.signUp,
      (_) => BlocProvider(
        create: (_) => SignUpBloc(),
        child: const SignUpScreen(),
      ),
    ),
    _route(
      AppRouterKeys.forgetPassword,
      (_) => BlocProvider(
        create: (_) => ForgetPasswordBloc(),
        child: const ForgetPasswordScreen(),
      ),
    ),
    _route(
      AppRouterKeys.createOrg,
      (_) => BlocProvider(
        create: (_) => CreateOrgBloc(),
        child: const CreateOrgScreen(),
      ),
    ),
    _route(
      AppRouterKeys.navbar,
      (_) => BlocProvider(
        create: (_) => NavbarBloc()..add(const NavbarStarted()),
        child: const NavbarScreen(),
      ),
    ),
    _route(
      AppRouterKeys.addProperty,
      (_) => BlocProvider(
        create: (_) => AddPropertyBloc(),
        child: const AddPropertyScreen(),
      ),
    ),
    GoRoute(
      path: '${AppRouterKeys.propertyDetails}/:id',
      name: AppRouterKeys.propertyDetails,
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return BlocProvider(
          create: (_) => PropertyDetailsBloc(id)..add(const PropertyDetailsLoaded()),
          child: PropertyDetailsScreen(id: id),
        );
      },
    ),
    GoRoute(
      path: '${AppRouterKeys.addStage}/:id',
      name: AppRouterKeys.addStage,
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return BlocProvider(
          create: (_) => AddStageBloc(id),
          child: const AddStageScreen(),
        );
      },
    ),
    GoRoute(
      path: '${AppRouterKeys.stageDetails}/:id',
      name: AppRouterKeys.stageDetails,
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        final propertyId = state.uri.queryParameters['propertyId'] ?? '';
        return BlocProvider(
          create: (_) => StageDetailsBloc(stageId: id, propertyId: propertyId)
            ..add(const StageDetailsLoaded()),
          child: const StageDetailsScreen(),
        );
      },
    ),
    GoRoute(
      path: '${AppRouterKeys.addExpense}/:id',
      name: AppRouterKeys.addExpense,
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        final propertyId = state.uri.queryParameters['propertyId'] ?? '';
        return BlocProvider(
          create: (_) => AddExpenseBloc(stageId: id, propertyId: propertyId),
          child: const AddExpenseScreen(),
        );
      },
    ),
    _route(
      AppRouterKeys.inviteMember,
      (_) => BlocProvider(
        create: (_) => InviteMemberBloc()..add(const InviteStarted()),
        child: const InviteMemberScreen(),
      ),
    ),
    _route(AppRouterKeys.archive, (_) => const ArchiveScreen()),
    _route(
      AppRouterKeys.syncStatus,
      (_) => BlocProvider(
        create: (_) => SettingsBloc()..add(const SettingsStarted()),
        child: const SyncStatusScreen(),
      ),
    ),
    _route(
      AppRouterKeys.acceptInvite,
      (_) => BlocProvider(
        create: (_) => TeamBloc(),
        child: const AcceptInviteScreen(),
      ),
    ),
  ],
);
