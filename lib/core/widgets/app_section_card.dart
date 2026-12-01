import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_section_header.dart';

/// A labelled section of a detail screen: [AppCard] with an optional
/// [AppSectionHeader] eyebrow on top of [children].
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({super.key, this.eyebrow, required this.children});

  /// Section label; empty or null renders the card without a header.
  final String? eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final label = eyebrow ?? '';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            AppSectionHeader(
              eyebrow: label,
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            ),
          ...children,
        ],
      ),
    );
  }
}
