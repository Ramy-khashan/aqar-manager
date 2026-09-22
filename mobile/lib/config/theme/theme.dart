import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/utils/constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.primaryDeep,
      surface: AppColors.lightCard,
      onSurface: AppColors.ink,
      error: AppColors.error,
    );
    return _base(scheme, brightness: Brightness.light).copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.cairo(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        color: AppColors.lightCard,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.primary.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x220A5C56)),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        indicatorColor: AppColors.primary,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.inkMuted,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: Colors.white,
        textStyle: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: Colors.white,
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightCard,
        elevation: 8,
        shadowColor: AppColors.primary.withValues(alpha: 0.08),
        indicatorColor: AppColors.gold.withValues(alpha: 0.22),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : AppColors.inkMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? AppColors.primary : AppColors.inkMuted,
            fontWeight: FontWeight.w700,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.lightCard,
        selectedIconTheme: IconThemeData(color: AppColors.primary),
        unselectedIconTheme: IconThemeData(color: AppColors.inkMuted),
        selectedLabelTextStyle: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: TextStyle(color: AppColors.inkMuted),
        indicatorColor: Color(0x33D4AF37),
      ),
      dividerTheme: const DividerThemeData(color: Color(0x1A0A5C56), space: 1),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.gold.withValues(alpha: 0.14),
        labelStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
        side: BorderSide.none,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.primary,
        titleTextStyle: GoogleFonts.cairo(color: AppColors.ink, fontWeight: FontWeight.w700, fontSize: 16),
        subtitleTextStyle: GoogleFonts.cairo(color: AppColors.inkMuted, fontSize: 13),
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.gold,
      secondary: AppColors.gold,
      onSecondary: AppColors.primaryDeep,
      surface: AppColors.primaryDark,
      onSurface: Colors.white,
      error: AppColors.error,
    );
    return _base(scheme, brightness: Brightness.dark).copyWith(
      scaffoldBackgroundColor: AppColors.primaryDeep,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.primaryDark,
        indicatorColor: AppColors.gold.withValues(alpha: 0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? AppColors.gold : Colors.white70);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? AppColors.gold : Colors.white70,
            fontWeight: FontWeight.w700,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.primaryDark,
        selectedIconTheme: IconThemeData(color: AppColors.gold),
        unselectedIconTheme: IconThemeData(color: Colors.white70),
        selectedLabelTextStyle: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800),
        unselectedLabelTextStyle: TextStyle(color: Colors.white70),
        indicatorColor: Color(0x33D4AF37),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.cardDark,
        textStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.cardDark,
        surfaceTintColor: Colors.transparent,
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppColors.cardDark,
        headerBackgroundColor: AppColors.primaryDark,
        headerForegroundColor: AppColors.gold,
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme, {required Brightness brightness}) {
    final dark = brightness == Brightness.dark;
    final baseText = GoogleFonts.cairoTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    final onSurface = scheme.onSurface;
    final radius = BorderRadius.circular(18);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: baseText.apply(bodyColor: onSurface, displayColor: onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: baseText.titleLarge?.copyWith(
          color: AppColors.gold,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? AppColors.cardDark : AppColors.lightCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.primaryDeep,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.darkField : Colors.white,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        alignLabelWithHint: false,
        hintStyle: TextStyle(color: dark ? const Color(0x99FFFFFF) : AppColors.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: dark ? const Color(0x66D4AF37) : const Color(0x3D0A5C56),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: dark ? const Color(0x66D4AF37) : const Color(0x3D0A5C56),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(
          color: dark ? Colors.white : AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            dark ? AppColors.cardDark : Colors.white,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.cardDark : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.gold,
        titleTextStyle: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        subtitleTextStyle: baseText.bodySmall?.copyWith(
          color: dark ? Colors.white70 : AppColors.inkMuted,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dark ? const Color(0x33FFFFFF) : const Color(0x1A0A5C56),
        space: 1,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: AppColors.gold,
        labelColor: AppColors.gold,
        unselectedLabelColor: dark ? Colors.white70 : AppColors.inkMuted,
      ),
    );
  }
}
