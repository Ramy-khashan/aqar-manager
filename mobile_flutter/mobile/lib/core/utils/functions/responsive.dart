import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum DeviceType { mobilePortrait, mobileLandscape, tablet }

enum OrientationType { portrait, landscape }

class ResponsiveUtils {
  const ResponsiveUtils._();

  static DeviceType getDeviceType(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final orientation = MediaQuery.orientationOf(context);
    if (size.width < 660) {
      return orientation == Orientation.portrait
          ? DeviceType.mobilePortrait
          : DeviceType.mobileLandscape;
    }
    return DeviceType.tablet;
  }

  static bool isTablet(BuildContext context) =>
      getDeviceType(context) == DeviceType.tablet;

  static T valueByDevice<T>({
    required BuildContext context,
    required T mobilePortrait,
    required T mobileLandscape,
    required T tablet,
  }) =>
      switch (getDeviceType(context)) {
        DeviceType.mobilePortrait => mobilePortrait,
        DeviceType.mobileLandscape => mobileLandscape,
        DeviceType.tablet => tablet,
      };

  static double responsiveFontScale(BuildContext context, double fontSize) =>
      valueByDevice(
        context: context,
        mobilePortrait: fontSize,
        mobileLandscape: fontSize * 1.1,
        tablet: fontSize * 1.3,
      );

  static double responsiveHorizontalPadding(BuildContext context) =>
      valueByDevice(
        context: context,
        mobilePortrait: 16,
        mobileLandscape: 20,
        tablet: 32,
      );

  static EdgeInsets responsivePadding(BuildContext context) => valueByDevice(
        context: context,
        mobilePortrait: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        mobileLandscape: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        tablet: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      );

  static int gridColumns(BuildContext context) => valueByDevice<int>(
        context: context,
        mobilePortrait: 1,
        mobileLandscape: 2,
        tablet: 2,
      );
}

extension ResponsiveContext on BuildContext {
  DeviceType get deviceType => ResponsiveUtils.getDeviceType(this);
  bool get isTablet => ResponsiveUtils.isTablet(this);
  bool get isPortrait => MediaQuery.orientationOf(this) == Orientation.portrait;
  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get responsivePadding => ResponsiveUtils.responsivePadding(this);
  double get responsiveHorizontalPadding =>
      ResponsiveUtils.responsiveHorizontalPadding(this);
  double responsiveFontScale(double size) =>
      ResponsiveUtils.responsiveFontScale(this, size).fontSize;

  T byDevice<T>({
    required T mobilePortrait,
    required T mobileLandscape,
    required T tablet,
  }) =>
      ResponsiveUtils.valueByDevice(
        context: this,
        mobilePortrait: mobilePortrait,
        mobileLandscape: mobileLandscape,
        tablet: tablet,
      );
}

class ScreenUtilWrapper extends StatelessWidget {
  const ScreenUtilWrapper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final orientation = MediaQuery.orientationOf(context);
    final Size designSize;
    if (size.width < 660) {
      designSize = orientation == Orientation.portrait
          ? const Size(375, 812)
          : const Size(812, 375);
    } else {
      designSize = const Size(1280, 800);
    }
    return ScreenUtilInit(
      designSize: designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => child!,
      child: child,
    );
  }
}

Future<void> initScreenUtils() => ScreenUtil.ensureScreenSize();

extension SizeExtension on num {
  double get width => w;
  double get height => h;
  double get fontSize => sp;
  double get radius => r;
}

class ResponsiveRowColumn extends StatelessWidget {
  const ResponsiveRowColumn({
    super.key,
    required this.children,
    required this.isTablet,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final List<Widget> children;
  final bool isTablet;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (isTablet) {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      );
    }
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
