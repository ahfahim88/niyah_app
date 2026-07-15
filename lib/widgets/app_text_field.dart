import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Labelled input field matching the Niyyah auth forms.
///
/// White fill, 60pt tall, 16pt radius; a 2pt orange border appears on focus.
/// Pass [isPassword] to render the eye toggle and obscure the value, [hasError]
/// to switch to the red error treatment, and [helperText] for the caption line.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.isPassword = false,
    this.suffix,
    this.onChanged,
    this.hasError = false,
    this.errorText,
    this.helperText,
    this.maxLines = 1,
    this.textInputAction,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool isPassword;

  /// Number of visible lines. Values > 1 make the field grow into a text area.
  final int maxLines;
  final TextInputAction? textInputAction;

  /// Custom trailing widget (ignored when [isPassword] is true).
  final Widget? suffix;
  final ValueChanged<String>? onChanged;

  /// Red border + red text treatment.
  final bool hasError;

  /// Text shown (in red) inside the field when [hasError] — overrides the value.
  final String? errorText;

  /// Caption shown beneath the field (e.g. password rules).
  final String? helperText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    Widget? suffixIcon;
    if (widget.isPassword) {
      suffixIcon = IconButton(
        splashRadius: 20,
        icon: Icon(
          _obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: widget.hasError ? errorColor : AppColors.black,
          size: 24,
        ),
        onPressed: () => setState(() => _obscured = !_obscured),
      );
    } else if (widget.suffix != null) {
      suffixIcon = widget.suffix;
    }

    final radius = BorderRadius.circular(AppSpacing.radius);
    final textColor = widget.hasError ? errorColor : AppColors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
          child: Text(widget.label, style: AppTextStyles.h3()),
        ),
        const SizedBox(height: AppSpacing.gap4),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.fieldHeight),
          child: TextField(
            controller: widget.controller,
            keyboardType: widget.maxLines > 1
                ? TextInputType.multiline
                : widget.keyboardType,
            textInputAction: widget.textInputAction,
            minLines: 1,
            maxLines: widget.isPassword ? 1 : widget.maxLines,
            obscureText: widget.isPassword && _obscured,
            onChanged: widget.onChanged,
            style: AppTextStyles.body(color: textColor),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              hintText: widget.errorText ?? widget.hint,
              hintStyle: widget.errorText != null
                  ? AppTextStyles.body(color: errorColor)
                  : AppTextStyles.body(color: AppColors.muted),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 11,
              ),
              suffixIcon: suffixIcon,
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: widget.hasError
                    ? BorderSide(color: errorColor, width: 2)
                    : BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: widget.hasError ? errorColor : AppColors.primary,
                  width: 2,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (widget.helperText != null) ...[
          const SizedBox(height: AppSpacing.gap8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
            child: Text(
              widget.helperText!,
              style: AppTextStyles.body(color: AppColors.black).copyWith(
                fontSize: 13,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
