import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_segmented_pill.dart';

/// Single nav-bar destination.
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Floating bottom navigation bar.
///
/// An [AppSegmentedPill] of labelled icons that hovers above the system
/// gesture bar / home indicator (via [appSystemBottomInset]) with a soft
/// indigo shadow.
class AppFloatingNavBar extends StatelessWidget {
  const AppFloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        appSystemBottomInset(context) + AppSpacing.sm,
      ),
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            boxShadow: t.elevationLg,
          ),
          child: AppSegmentedPill<int>(
            height: kAppNavBarHeight,
            trackColor: t.surfaceContainerLowest,
            selected: currentIndex,
            onChanged: onTap,
            iconSize: AppIconSize.md,
            showIconLabels: true,
            segments: [
              for (var i = 0; i < items.length; i++)
                AppPillSegment(
                  value: i,
                  label: items[i].label,
                  icon: items[i].icon,
                  activeIcon: items[i].activeIcon,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
