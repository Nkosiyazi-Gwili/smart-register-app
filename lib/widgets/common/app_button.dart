import 'package:flutter/material.dart';

enum ButtonVariant { primary, outlined, text }

class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final ButtonVariant variant;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.variant = ButtonVariant.primary,
    this.width,
    this.height = 48.0,
    this.backgroundColor,
    this.textColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget buttonChild = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == ButtonVariant.primary ? Colors.white : theme.primaryColor,
            ),
          )
        : Text(
            text,
            style: TextStyle(
              color: _getTextColor(theme),
              fontWeight: FontWeight.w600,
            ),
          );

    return SizedBox(
      width: width,
      height: height,
      child: variant == ButtonVariant.outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: _getTextColor(theme),
                side: BorderSide(color: theme.primaryColor),
              ),
              child: buttonChild,
            )
          : variant == ButtonVariant.text
              ? TextButton(
                  onPressed: onPressed,
                  child: buttonChild,
                )
              : ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: backgroundColor ?? theme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: buttonChild,
                ),
    );
  }

  Color _getTextColor(ThemeData theme) {
    if (textColor != null) return textColor!;
    return variant == ButtonVariant.primary ? Colors.white : theme.primaryColor;
  }
}