import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';

/// Underlined teal tappable text. Defaults to [AppTextStyles.link]
/// (Poppins 12, used for "Forgot Password?"); [AuthFooterText] passes
/// [AppTextStyles.footerLink].
class LinkText extends StatelessWidget {
  const LinkText({
    super.key,
    required this.text,
    this.onTap,
    this.style = AppTextStyles.link,
  });

  final String text;
  final VoidCallback? onTap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(text, style: style),
    );
  }
}
