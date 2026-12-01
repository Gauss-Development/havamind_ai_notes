import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';

/// One choice in an [AppSegmentedPill].
///
/// With [icon] set the segment shows the icon and [label] becomes its
/// accessibility label; otherwise it shows [label] as text.
class AppPillSegment<T> {
  const AppPillSegment({
    required this.value,
    required this.label,
    this.icon,
    this.activeIcon,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Icon while selected. Defaults to [icon].
  final IconData? activeIcon;
}

/// Segmented switch with a gradient indicator that slides to the selection.
///
/// One component for the floating nav bar, the sign-in / sign-up switch and
/// the theme picker. Each segment takes the full track height, so the tap
/// target is never below [AppTapTarget.minSize].
///
/// Segments split the available width equally; pass [segmentWidth] to give
/// each a fixed width instead (needed inside a [Row]).
class AppSegmentedPill<T> extends StatelessWidget {
  const AppSegmentedPill({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    this.height = AppTapTarget.minSize + 2 * AppSpacing.xs,
    this.segmentWidth,
    this.trackColor,
    this.iconSize = AppIconSize.lg,
    this.showIconLabels = false,
  }) : assert(height >= AppTapTarget.minSize),
       assert(segmentWidth == null || segmentWidth >= AppTapTarget.minSize);

  final List<AppPillSegment<T>> segments;
  final T selected;

  /// Called with the tapped segment's value when it is not already selected.
  final ValueChanged<T> onChanged;
  final bool enabled;
  final double height;
  final double? segmentWidth;

  /// Defaults to `surfaceContainerHigh`, which reads on both page and card.
  final Color? trackColor;
  final double iconSize;

  /// Icon segments also show their label, under the icon (nav bar).
  final bool showIconLabels;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final index = segments.indexWhere((s) => s.value == selected);
    final radius = BorderRadius.circular(AppTokens.radiusFull);

    final pill = Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor ?? t.surfaceContainerHigh,
        borderRadius: radius,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / segments.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositioned(
                  duration: AppMotion.normal,
                  curve: AppMotion.standard,
                  top: 0,
                  bottom: 0,
                  left: slot * index,
                  width: slot,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: t.primaryGradient,
                        borderRadius: radius,
                        boxShadow: t.elevationMd,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final segment in segments)
                    Expanded(
                      child: _Segment(
                        segment: segment,
                        selected: segment.value == selected,
                        enabled: enabled,
                        iconSize: iconSize,
                        showIconLabel: showIconLabels,
                        onTap: () {
                          if (segment.value != selected) {
                            onChanged(segment.value);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Disabled reads as inactive at a glance, like M3 disabled controls.
    final faded = AnimatedOpacity(
      opacity: enabled ? 1 : 0.5,
      duration: AppMotion.fast,
      child: pill,
    );
    final width = segmentWidth;
    if (width == null) return faded;
    return SizedBox(width: width * segments.length, child: faded);
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.enabled,
    required this.iconSize,
    required this.showIconLabel,
    required this.onTap,
  });

  final AppPillSegment<T> segment;
  final bool selected;
  final bool enabled;
  final double iconSize;
  final bool showIconLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final color = selected ? t.onPrimaryButton : t.onSurfaceVariant;
    final icon = segment.icon;

    Widget content;
    if (icon != null) {
      content = AnimatedScale(
        scale: selected ? 1.0 : 0.9,
        duration: AppMotion.normal,
        curve: AppMotion.emphasized,
        child: AnimatedSwitcher(
          duration: AppMotion.fast,
          child: Icon(
            selected ? segment.activeIcon ?? icon : icon,
            key: ValueKey(selected),
            size: iconSize,
            color: color,
          ),
        ),
      );
      if (showIconLabel) {
        content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            content,
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                curve: AppMotion.standard,
                style: textTheme.labelSmall!.copyWith(color: color),
                child: Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        );
      }
    } else {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: AnimatedDefaultTextStyle(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          style: textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
          child: Text(
            segment.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: segment.label,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Center(child: content),
      ),
    );
  }
}
