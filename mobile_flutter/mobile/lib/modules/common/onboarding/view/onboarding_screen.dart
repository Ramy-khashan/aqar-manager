import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';

import '../../../../config/router/app_router_keys.dart';
import '../../../../core/components/app_widgets.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/app_enums.dart';
import '../../../../core/utils/constants/storage_keys.dart';
import '../../../../core/utils/functions/preference_utils.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/router_handler.dart';
import '../../../../core/utils/functions/service_locator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    ('onboard_roles_title', 'onboard_roles_body', PhosphorIconsRegular.usersThree),
    ('onboard_work_title', 'onboard_work_body', PhosphorIconsRegular.buildings),
    ('onboard_owner_title', 'onboard_owner_body', PhosphorIconsRegular.eye),
    ('onboard_start_title', 'onboard_start_body', PhosphorIconsRegular.rocketLaunch),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await sl<PreferenceUtils>().setBool(StorageKeys.onboarded, true);
    if (!mounted) return;
    RouterHandler.navigate(
      context,
      AppRouterKeys.signIn,
      routerType: RouterType.goName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: context.responsivePadding,
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _finish,
                  child: Text('skip'.tr()),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _pages.length,
                  itemBuilder: (context, i) {
                    final page = _pages[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                          child: Icon(page.$3, color: AppColors.primary, size: 40),
                        ),
                        SizedBox(height: 24.height),
                        Text(
                          page.$1.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.accent(context),
                            fontWeight: FontWeight.w800,
                            fontSize: context.responsiveFontScale(22),
                          ),
                        ),
                        SizedBox(height: 12.height),
                        Text(
                          page.$2.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mutedText(context),
                            height: 1.5,
                            fontSize: context.responsiveFontScale(15),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => Container(
                    width: _page == i ? 18 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: _page == i
                          ? AppColors.accent(context)
                          : AppColors.track(context),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.height),
              AppButton(
                label: _page == _pages.length - 1 ? 'get_started'.tr() : 'continue'.tr(),
                onPressed: () {
                  if (_page == _pages.length - 1) {
                    _finish();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
              SizedBox(height: 12.height),
            ],
          ),
        ),
      ),
    );
  }
}
