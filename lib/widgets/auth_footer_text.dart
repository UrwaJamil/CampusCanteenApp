import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'link_text.dart';

/// Footer such as "Don't have an account? Sign up": system sans 14
/// (Figma: Helvetica) in #090909 plus an underlined teal link, centred in
/// the 16px-high Figma box.
class AuthFooterText extends StatelessWidget {
  const AuthFooterText({
    super.key,
    required this.text,
    required this.linkText,
    this.onLinkTap,
  });

  final String text;
  final String linkText;
  final VoidCallback? onLinkTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.footerHeight),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('$text ', style: AppTextStyles.footerText),
            LinkText(
              text: linkText,
              onTap: onLinkTap,
              style: AppTextStyles.footerLink,
            ),
          ],
        ),
      ),
    );
  }
}
