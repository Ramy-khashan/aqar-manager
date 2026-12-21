import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/constants/app_colors.dart';
import '../utils/functions/responsive.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {
    final resolved = size ?? context.byDevice(mobilePortrait: 120, mobileLandscape: 96, tablet: 180);
    return Image.asset(
      AppImages.logo,
      width: resolved,
      height: resolved,
      fit: BoxFit.contain,
    );
  }
}

class AuthChrome extends InheritedWidget {
  const AuthChrome({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthChrome>() != null;

  @override
  bool updateShouldNotify(AuthChrome oldWidget) => false;
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final brand = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(size: tablet ? 168 : 118)
            .animate()
            .fadeIn()
            .scale(begin: const Offset(0.86, 0.86)),
        SizedBox(height: 12.height),
        Text(
          'AQAR MANAGER',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            fontSize: context.responsiveFontScale(28),
          ),
        ),
        SizedBox(height: 6.height),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: context.responsiveFontScale(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 8.height),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: context.responsiveFontScale(13),
            ),
          ),
        ],
      ],
    );

    final form = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: tablet ? 460 : 520),
      child: child,
    );

    return AuthChrome(
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.auth),
          child: SafeArea(
            child: Stack(
              children: [
                if (showBack)
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      color: Colors.white,
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(PhosphorIconsRegular.caretLeft),
                    ),
                  ),
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsiveHorizontalPadding,
                      vertical: 24.height,
                    ),
                    child: ResponsiveRowColumn(
                      isTablet: tablet,
                      children: [
                        if (tablet) Expanded(child: Center(child: brand)),
                        if (!tablet) brand,
                        SizedBox(height: 28.height, width: 40.width),
                        if (tablet)
                          Expanded(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [form, if (footer != null) footer!],
                              ),
                            ),
                          )
                        else ...[
                          form,
                          if (footer != null) footer!,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final auth = AuthChrome.of(context);
    final fill = auth ? Colors.white : AppColors.inkFill(context);
    final onFill = auth ? AppColors.ink : AppColors.onInkFill(context);
    final child = loading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: outlined ? AppColors.accent(context) : onFill,
            ),
          )
        : Text(label);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16.radius),
    );
    final textStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: context.responsiveFontScale(16),
    );
    return SizedBox(
      width: double.infinity,
      height: 52.height,
      child: outlined
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: auth ? Colors.white : AppColors.titleText(context),
                side: BorderSide(
                  color: auth ? Colors.white54 : AppColors.border(context),
                ),
                textStyle: textStyle,
                shape: shape,
              ),
              onPressed: loading ? null : onPressed,
              child: child,
            )
          : FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: fill,
                foregroundColor: onFill,
                textStyle: textStyle,
                shape: shape,
              ),
              onPressed: loading ? null : onPressed,
              child: child,
            ),
    );
  }
}

class AppFieldTitle extends StatelessWidget {
  const AppFieldTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final auth = AuthChrome.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 2.width, bottom: 6.height),
      child: Text(
        text,
        style: TextStyle(
          color: auth ? Colors.white : AppColors.titleText(context),
          fontWeight: FontWeight.w700,
          fontSize: context.responsiveFontScale(14),
        ),
      ),
    );
  }
}

InputDecoration appInputDecoration(BuildContext context, {String? errorText}) {
  final auth = AuthChrome.of(context);
  final radius = BorderRadius.circular(14.radius);
  final idle = auth ? const Color(0x33FFFFFF) : AppColors.border(context);
  final focus = auth ? Colors.white : AppColors.accent(context);
  final danger = AppColors.danger(context);
  return InputDecoration(
    filled: true,
    fillColor: auth ? Colors.white : AppColors.fieldFill(context),
    floatingLabelBehavior: FloatingLabelBehavior.never,
    errorText: errorText,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.width, vertical: 14.height),
    border: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: idle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: idle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: focus, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: danger, width: 1.6),
    ),
  );
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.prefixIcon,
    this.showTitle = true,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final IconData? prefixIcon;
  final bool showTitle;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden;

  @override
  void initState() {
    super.initState();
    _hidden = widget.obscure;
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthChrome.of(context);
    final field = TextFormField(
      controller: widget.controller,
      obscureText: widget.obscure && _hidden,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      style: TextStyle(
        color: auth ? AppColors.ink : AppColors.fieldText(context),
        fontWeight: FontWeight.w500,
      ),
      cursorColor: auth ? AppColors.ink : AppColors.accent(context),
      decoration: appInputDecoration(context).copyWith(
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, color: AppColors.mutedText(context), size: 20),
        suffixIcon: widget.obscure
            ? IconButton(
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                  _hidden ? PhosphorIconsRegular.eye : PhosphorIconsRegular.eyeSlash,
                  color: AppColors.mutedText(context),
                  size: 20,
                ),
              )
            : null,
      ),
    );
    if (!widget.showTitle) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldTitle(widget.label),
        field,
      ],
    );
  }
}

class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.title,
    required this.onTap,
    required this.child,
    this.errorText,
    this.icon = PhosphorIconsRegular.caretDown,
  });

  final String title;
  final VoidCallback onTap;
  final Widget child;
  final String? errorText;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldTitle(title),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14.radius),
            child: InputDecorator(
              decoration: appInputDecoration(context, errorText: errorText),
              child: Row(
                children: [
                  Expanded(child: child),
                  Icon(icon, color: AppColors.mutedText(context), size: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.title,
    required this.items,
    required this.onChanged,
    this.value,
    this.validator,
  });

  final String title;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      key: ValueKey(value),
      initialValue: value,
      validator: validator,
      builder: (field) {
        DropdownMenuItem<T>? selected;
        for (final item in items) {
          if (item.value == value) {
            selected = item;
            break;
          }
        }
        final textColor = AppColors.fieldText(context);
        return AppPickerField(
          title: title,
          errorText: field.errorText,
          onTap: () async {
            final picked = await showModalBottomSheet<T>(
              context: context,
              backgroundColor: AppColors.menu(context),
              showDragHandle: true,
              builder: (ctx) {
                return SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(8.width, 0, 8.width, 16.height),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: AppColors.titleText(ctx),
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8.height),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: items.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              color: AppColors.fieldBorder(ctx).withValues(alpha: 0.4),
                            ),
                            itemBuilder: (_, i) {
                              final item = items[i];
                              final isSelected = item.value == value;
                              return ListTile(
                                selected: isSelected,
                                selectedTileColor:
                                    AppColors.accent(ctx).withValues(alpha: 0.10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                title: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: AppColors.fieldText(ctx),
                                    fontWeight:
                                        isSelected ? FontWeight.w700 : FontWeight.w500,
                                  ),
                                  child: item.child,
                                ),
                                trailing: isSelected
                                    ? Icon(PhosphorIconsBold.check,
                                        color: AppColors.accent(ctx))
                                    : null,
                                onTap: () => Navigator.pop(ctx, item.value),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
            if (picked != null) {
              field.didChange(picked);
              onChanged(picked);
            }
          },
          child: selected == null
              ? Text(
                  'select'.tr(),
                  style: TextStyle(
                    color: AppColors.mutedText(context),
                    fontWeight: FontWeight.w600,
                  ),
                )
              : DefaultTextStyle.merge(
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                  child: selected.child,
                ),
        );
      },
    );
  }
}

class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 2.width, bottom: 6.height, top: 18.height),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.titleText(context),
          fontWeight: FontWeight.w700,
          fontSize: context.responsiveFontScale(14),
        ),
      ),
    );
  }
}

class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        strokeWidth: 2.4,
        color: AppColors.accent(context),
      ),
    );
  }
}

class AppEmpty extends StatelessWidget {
  const AppEmpty({super.key, this.message, this.actionLabel, this.onAction});
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 72),
            SizedBox(height: 12.height),
            Text(
              message ?? 'no_items'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText(context)),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: 16.height),
              SizedBox(
                width: 220,
                child: AppButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ).animate().fadeIn().slideY(begin: 0.08, end: 0),
      ),
    );
  }
}

class FadeSlide extends StatelessWidget {
  const FadeSlide({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(duration: 350.ms, delay: (60 * index).ms)
        .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
  }
}
