import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';

/// Placeholder content: [header] (a title or a back bar) at the top,
/// "Coming soon" centred below and an optional [footer] at the bottom.
/// Admin tabs / drawer screens that are built in later prompts.
class ComingSoonBody extends StatelessWidget {
  const ComingSoonBody({super.key, required this.header, this.footer});

  final Widget header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.adminPaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.adminHeaderTop),
            header,
            const Expanded(
              child: Center(
                child: Text(
                  AppStrings.comingSoon,
                  style: AppTextStyles.emptyState,
                ),
              ),
            ),
            if (footer != null) ...[
              SafeArea(top: false, child: footer!),
              const SizedBox(height: AppSizes.comingSoonFooterBottom),
            ],
          ],
        ),
      ),
    );
  }
}
