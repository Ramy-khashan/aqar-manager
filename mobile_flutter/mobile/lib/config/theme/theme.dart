import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/utils/constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.ink,
      onSecondary: AppColors.bg,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.error,
      outline: AppColors.line,
    );
    return _base(scheme, brightness: Brightness.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primaryDark,
      onPrimary: AppColors.onPrimaryDark,
      secondary: AppColors.inkDark,
      onSecondary: AppColors.bgDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.inkDark,
      error: AppColors.errorDark,
      outline: AppColors.lineDark,
    );
    return _base(scheme, brightness: Brightness.dark);
  }

  static ThemeData _base(ColorScheme scheme, {required Brightness brightness}) {
    final dark = brightness == Brightness.dark;
    final bg = dark ? AppColors.bgDark : AppColors.bg;
    final surface = dark ? AppColors.surfaceDark : AppColors.surface;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final muted = dark ? AppColors.mutedDark : AppColors.muted;
    final line = dark ? AppColors.lineDark : AppColors.line;
    final accent = dark ? AppColors.primaryDark : AppColors.primary;

    final baseText = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    final fieldRadius = BorderRadius.circular(14);

    OutlineInputBorder outline([Color? color, double width = 1]) =>
        OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: color ?? line, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      splashFactory: InkRipple.splashFactory,
      textTheme: baseText.apply(bodyColor: ink, displayColor: ink).copyWith(
            headlineSmall: baseText.headlineSmall?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: ink,
            ),
            titleMedium: baseText.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
            titleSmall: baseText.titleSmall?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
            bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 14, color: ink),
            bodySmall: baseText.bodySmall?.copyWith(fontSize: 13, color: muted),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: baseText.titleLarge?.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
        iconTheme: IconThemeData(color: ink),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: line),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: dark ? AppColors.onPrimaryDark : AppColors.onPrimary,
        elevation: 4,
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bg,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        hintStyle: TextStyle(color: muted, fontWeight: FontWeight.w400),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: outline(),
        enabledBorder: outline(),
        focusedBorder: outline(accent, 1.6),
        errorBorder: outline(scheme.error),
        focusedErrorBorder: outline(scheme.error, 1.6),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: ink, fontWeight: FontWeight.w500),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 66,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(size: 22, color: selected ? accent : muted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            color: selected ? ink : muted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: Colors.transparent,
        selectedIconTheme: IconThemeData(color: accent),
        unselectedIconTheme: IconThemeData(color: muted),
        selectedLabelTextStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: TextStyle(color: muted),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: line),
        ),
        textStyle: TextStyle(color: ink, fontWeight: FontWeight.w500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: line),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: accent,
        headerForegroundColor: dark ? AppColors.onPrimaryDark : AppColors.onPrimary,
      ),
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: ink,
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w500, fontSize: 13),
        secondaryLabelStyle: TextStyle(color: bg, fontWeight: FontWeight.w500),
        side: BorderSide(color: line),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: accent,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: ink,
        unselectedLabelColor: muted,
        dividerColor: line,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: accent,
        titleTextStyle: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: ink,
        ),
        subtitleTextStyle: baseText.bodySmall?.copyWith(color: muted, fontSize: 13),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: line,
        circularTrackColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(color: bg, fontWeight: FontWeight.w500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
