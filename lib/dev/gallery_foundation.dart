// Gallery section owned by dilshod: tokens, type scale and AppSegmentedPill.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_segmented_pill.dart';
import 'package:sample/core/widgets/obsidian_floating_nav_bar.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

List<Widget> foundationGallery(BuildContext context) {
  final t = context.appTokens;
  final text = Theme.of(context).textTheme;

  return [
    const _Title('Surfaces · contrast vs page'),
    Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, color) in [
          ('surface', t.surface),
          ('lowest (card)', t.surfaceContainerLowest),
          ('low', t.surfaceContainerLow),
          ('container', t.surfaceContainer),
          ('high', t.surfaceContainerHigh),
          ('bright', t.surfaceBright),
          ('outlineVariant', t.outlineVariant),
        ])
          _Swatch(
            name: name,
            color: color,
            onColor: t.onSurface,
            ratio: _contrast(color, t.surface),
          ),
      ],
    ),
    const _Title('Semantic · on-color on color'),
    Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, color, on) in [
          ('primary', t.primary, t.onPrimaryButton),
          ('success', t.success, t.onSuccess),
          ('danger', t.danger, t.onDanger),
          ('info', t.info, t.onInfo),
          ('warning', t.warning, t.onWarning),
          ('favorite', t.favorite, t.onFavorite),
        ])
          _Swatch(
            name: name,
            color: color,
            onColor: on,
            ratio: _contrast(on, color),
          ),
      ],
    ),
    const _Title('Accent text on card'),
    _Card(
      child: Wrap(
        spacing: AppSpacing.base,
        runSpacing: AppSpacing.sm,
        children: [
          for (final (name, color) in [
            ('primary', t.primary),
            ('secondary', t.secondary),
            ('tertiary', t.tertiary),
            ('warning', t.warning),
            ('success', t.success),
            ('danger', t.danger),
          ])
            Text(
              '$name ${_contrast(color, t.surfaceContainerLowest).toStringAsFixed(1)}',
              style: text.labelLarge?.copyWith(color: color),
            ),
        ],
      ),
    ),
    const _Title('Type scale'),
    _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ЭТАП ПРОДАЖ', style: text.eyebrow.copyWith(color: t.primary)),
          Text('01:23:45', style: text.timer),
          for (final (name, style) in [
            ('displaySmall', text.displaySmall),
            ('headlineLarge', text.headlineLarge),
            ('headlineSmall', text.headlineSmall),
            ('titleLarge', text.titleLarge),
            ('titleSmall', text.titleSmall),
            ('bodyLarge', text.bodyLarge),
            ('bodyMedium', text.bodyMedium),
            ('bodySmall', text.bodySmall),
            ('labelLarge', text.labelLarge),
            ('labelSmall', text.labelSmall),
          ])
            Text('$name · Встреча с командой', style: style),
        ],
      ),
    ),
    const _Title('Radii'),
    Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (name, r) in [
          ('xs', AppTokens.radiusXs),
          ('sm', AppTokens.radiusSm),
          ('md', AppTokens.radiusMd),
          ('lg', AppTokens.radiusLg),
          ('xl', AppTokens.radiusXl),
          ('xxl', AppTokens.radiusXxl),
        ])
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(r),
            ),
            child: Text('$name ${r.toInt()}', style: text.labelMedium),
          ),
      ],
    ),
    const _Title('AppSegmentedPill · text'),
    const _PillDemo(),
    const _Title('AppSegmentedPill · icons, fixed width (theme)'),
    const _PillDemo(icons: true),
    const _Title('AppSegmentedPill · disabled'),
    const _PillDemo(enabled: false),
    const _Title('AppFloatingNavBar · labels on every tab'),
    const _NavDemo(),
    const _Title('Profile rows · AppCard + AppListRow trailing'),
    const _ProfileRowsDemo(),
  ];
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.base),
    decoration: BoxDecoration(
      color: context.appTokens.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
    ),
    child: child,
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.color,
    required this.onColor,
    required this.ratio,
  });

  final String name;
  final Color color;
  final Color onColor;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: onColor);
    return Container(
      width: 104,
      height: 72,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: style),
          Text(ratio.toStringAsFixed(2), style: style),
        ],
      ),
    );
  }
}

class _PillDemo extends StatefulWidget {
  const _PillDemo({this.icons = false, this.enabled = true});

  final bool icons;
  final bool enabled;

  @override
  State<_PillDemo> createState() => _PillDemoState();
}

class _PillDemoState extends State<_PillDemo> {
  int _value = 0;

  @override
  Widget build(BuildContext context) {
    const icons = [
      (Icons.description_outlined, Icons.description_rounded),
      (Icons.favorite_border_rounded, Icons.favorite_rounded),
      (Icons.person_outline_rounded, Icons.person_rounded),
    ];
    final pill = AppSegmentedPill<int>(
      selected: _value,
      enabled: widget.enabled,
      onChanged: (v) => setState(() => _value = v),
      height: widget.icons
          ? AppTapTarget.minSize
          : AppTapTarget.minSize + 2 * AppSpacing.xs,
      segmentWidth: widget.icons ? AppTapTarget.minSize : null,
      iconSize: AppIconSize.md,
      segments: [
        for (var i = 0; i < 3; i++)
          AppPillSegment(
            value: i,
            label: ['Войти', 'Создать аккаунт', 'Третий'][i],
            icon: widget.icons ? icons[i].$1 : null,
            activeIcon: widget.icons ? icons[i].$2 : null,
          ),
      ],
    );
    return Align(alignment: Alignment.centerLeft, child: pill);
  }
}

class _NavDemo extends StatefulWidget {
  const _NavDemo();

  @override
  State<_NavDemo> createState() => _NavDemoState();
}

class _NavDemoState extends State<_NavDemo> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The real bar, minus the device bottom inset it normally clears.
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: AppFloatingNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          AppNavItem(
            icon: Icons.description_outlined,
            activeIcon: Icons.description_rounded,
            label: l10n.navMeetings,
          ),
          AppNavItem(
            icon: Icons.favorite_border_rounded,
            activeIcon: Icons.favorite_rounded,
            label: l10n.favorites,
          ),
          AppNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

class _ProfileRowsDemo extends StatefulWidget {
  const _ProfileRowsDemo();

  @override
  State<_ProfileRowsDemo> createState() => _ProfileRowsDemoState();
}

class _ProfileRowsDemoState extends State<_ProfileRowsDemo> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Column(
        children: [
          AppListRow(
            icon: Icons.palette_rounded,
            title: l10n.appearance,
            subtitle: switch (_mode) {
              ThemeMode.system => l10n.themeModeSystem,
              ThemeMode.light => l10n.lightTheme,
              ThemeMode.dark => l10n.darkTheme,
            },
            trailing: AppSegmentedPill<ThemeMode>(
              height: AppTapTarget.minSize,
              segmentWidth: AppTapTarget.minSize,
              iconSize: AppIconSize.md,
              selected: _mode,
              onChanged: (m) => setState(() => _mode = m),
              segments: [
                AppPillSegment(
                  value: ThemeMode.system,
                  label: l10n.themeModeSystem,
                  icon: Icons.brightness_auto_outlined,
                ),
                AppPillSegment(
                  value: ThemeMode.light,
                  label: l10n.light,
                  icon: Icons.light_mode_outlined,
                ),
                AppPillSegment(
                  value: ThemeMode.dark,
                  label: l10n.dark,
                  icon: Icons.dark_mode_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppListRow(
            icon: Icons.description_outlined,
            title: l10n.profilePrivacyPolicy,
            trailing: Icon(
              Icons.open_in_new_rounded,
              size: AppIconSize.sm,
              color: t.onSurfaceVariant,
            ),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
