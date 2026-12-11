import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/back_title_bar.dart';
import '../../widgets/coming_soon_body.dart';

/// TEMPORARY admin screen (Riders, Setting): standard back button +
/// [title] + "Coming soon", and an optional [footer] at the bottom (Setting:
/// "Re-seed sample data").
class AdminPlaceholderView extends StatelessWidget {
  const AdminPlaceholderView({super.key, required this.title, this.footer});

  final String title;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ComingSoonBody(
        header: BackTitleBar(title: title, onBack: Get.back),
        footer: footer,
      ),
    );
  }
}
