import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';

/// Layout shared by SignInView and SignUpView.
///
/// - Top: inside SafeArea, so Figma tops are used minus the 44px status bar.
/// - [children] are laid out top-down inside the 39px screen padding.
/// - [footer] is pinned with its bottom edge [AppSizes.footerBottomSpacing]
///   (63) above the physical screen bottom, as in Figma (this includes the
///   34px home indicator, so SafeArea's bottom inset is not added on top).
///   If the system inset is ever larger, the inset wins.
/// - When content is taller than the screen (small phones, keyboard open)
///   everything scrolls: LayoutBuilder + SingleChildScrollView +
///   ConstrainedBox(minHeight) + IntrinsicHeight + Spacer.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.children, required this.footer});

  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final bottomGap = math.max(
      AppSizes.footerBottomSpacing,
      MediaQuery.viewPaddingOf(context).bottom,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.screenPaddingH,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...children,
                    const Spacer(),
                    const SizedBox(height: AppSizes.footerMinTopGap),
                    footer,
                    SizedBox(height: bottomGap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
