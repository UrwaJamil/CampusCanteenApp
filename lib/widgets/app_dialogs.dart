import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'custom_text_field.dart';

/// Shared dialogs (white, radius 12, Poppins). Each `show` returns when
/// the dialog closes.
class AppDialogs {
  AppDialogs._();

  /// [title] / [message] with Cancel + [confirmText] (red when
  /// [destructive]). True only if confirmed.
  static Future<bool> confirm({
    required String title,
    required String message,
    required String confirmText,
    bool destructive = false,
  }) async {
    final result = await Get.dialog<bool>(
      _AppDialog(
        title: title,
        content: Text(message, style: AppTextStyles.dialogBody),
        actions: [
          _DialogAction(
            text: AppStrings.cancel,
            onTap: () => Get.back(result: false),
          ),
          _DialogAction(
            text: confirmText,
            destructive: destructive,
            onTap: () => Get.back(result: true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Message with a single OK.
  static Future<void> info({required String title, required String message}) =>
      Get.dialog<void>(
        _AppDialog(
          title: title,
          content: Text(message, style: AppTextStyles.dialogBody),
          actions: [_DialogAction(text: AppStrings.ok, onTap: Get.back)],
        ),
      );

  /// Asks for the password (obscured). Null if cancelled or left empty.
  static Future<String?> password({
    required String title,
    required String message,
  }) async {
    final result = await Get.dialog<String>(
      _PasswordPrompt(title: title, message: message),
    );
    return (result == null || result.isEmpty) ? null : result;
  }
}

/// Owns its TextEditingController, so it is disposed with the dialog.
class _PasswordPrompt extends StatefulWidget {
  const _PasswordPrompt({required this.title, required this.message});

  final String title;
  final String message;

  @override
  State<_PasswordPrompt> createState() => _PasswordPromptState();
}

class _PasswordPromptState extends State<_PasswordPrompt> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AppDialog(
      title: widget.title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message, style: AppTextStyles.dialogBody),
          const SizedBox(height: AppSizes.dialogFieldGap),
          CustomTextField(
            hint: AppStrings.passwordHint,
            controller: _controller,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (v) => Get.back(result: v),
          ),
        ],
      ),
      actions: [
        _DialogAction(text: AppStrings.cancel, onTap: Get.back),
        _DialogAction(
          text: AppStrings.confirm,
          destructive: true,
          onTap: () => Get.back(result: _controller.text),
        ),
      ],
    );
  }
}

class _AppDialog extends StatelessWidget {
  const _AppDialog({
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.dialogRadius),
      ),
      title: Text(title, style: AppTextStyles.dialogTitle),
      content: content,
      actions: actions,
    );
  }
}

class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.text,
    required this.onTap,
    this.destructive = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        text,
        style: destructive
            ? AppTextStyles.dialogActionDestructive
            : AppTextStyles.dialogAction,
      ),
    );
  }
}
