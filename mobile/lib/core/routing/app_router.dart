import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aqar_manager/features/auth/session.dart';
import 'package:aqar_manager/features/auth/presentation/login_screen.dart';
import 'package:aqar_manager/features/auth/presentation/register_screen.dart';
import 'package:aqar_manager/features/auth/presentation/create_org_screen.dart';
import 'package:aqar_manager/features/onboarding/language_screen.dart';
import 'package:aqar_manager/features/home/home_shell.dart';
import 'package:aqar_manager/features/properties/presentation/add_property_screen.dart';
import 'package:aqar_manager/features/properties/presentation/property_details_screen.dart';
import 'package:aqar_manager/features/stages/presentation/add_stage_screen.dart';
import 'package:aqar_manager/features/stages/presentation/stage_details_screen.dart';
import 'package:aqar_manager/features/expenses/presentation/add_expense_screen.dart';
import 'package:aqar_manager/features/team/presentation/invite_member_screen.dart';
import 'package:aqar_manager/features/settings/sync_status_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefresh(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (session.loading && loc != '/splash') return '/splash';
      if (!session.loading && loc == '/splash') {
        return session.isLoggedIn
            ? (session.organization == null ? '/create-org' : '/home')
            : '/language';
      }
      if (!session.loading &&
          session.isLoggedIn &&
          session.organization == null &&
          loc != '/create-org') {
        return '/create-org';
      }
      if (!session.loading &&
          !session.isLoggedIn &&
          !{'/login', '/register', '/language'}.contains(loc)) {
        return '/language';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/language', builder: (_, __) => const LanguageScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/create-org', builder: (_, __) => const CreateOrgScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
      GoRoute(path: '/properties/new', builder: (_, __) => const AddPropertyScreen()),
      GoRoute(
        path: '/properties/:id',
        builder: (_, state) => PropertyDetailsScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/properties/:id/stages/new',
        builder: (_, state) => AddStageScreen(propertyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/stages/:id',
        builder: (_, state) => StageDetailsScreen(
          stageId: state.pathParameters['id']!,
          propertyId: state.uri.queryParameters['propertyId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/stages/:id/expenses/new',
        builder: (_, state) => AddExpenseScreen(
          stageId: state.pathParameters['id']!,
          propertyId: state.uri.queryParameters['propertyId'] ?? '',
        ),
      ),
      GoRoute(path: '/team/invite', builder: (_, __) => const InviteMemberScreen()),
      GoRoute(path: '/settings/sync', builder: (_, __) => const SyncStatusScreen()),
    ],
  );
});

class GoRouterRefresh extends ChangeNotifier {
  GoRouterRefresh(this.ref) {
    ref.listen(sessionProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('app_name'.tr(), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
