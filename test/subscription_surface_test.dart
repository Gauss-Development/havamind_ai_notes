import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_state.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_detail_sheet.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_labels.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_status_card.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

UsageInfo _usage(int usedMin, int limitMin) => UsageInfo(
  usedSeconds: usedMin * 60,
  limitSeconds: limitMin * 60,
  tier: SubscriptionTier.free,
  periodStart: DateTime(2026, 12),
  periodEnd: DateTime(2027),
);

const _pro = SubscriptionStatus(
  isActive: true,
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  willRenew: true,
);

Widget _app(Widget home, {ThemeData? theme, String locale = 'en'}) =>
    MaterialApp(
      theme: theme ?? buildObsidianTheme(),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    );

void main() {
  testWidgets('quota color: primary, secondary, warning, danger by usage', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final t = ctx.appTokens;
    expect(_usage(9, 30).quotaColor(ctx), t.primary);
    expect(_usage(18, 30).quotaColor(ctx), t.secondary);
    expect(_usage(27, 30).quotaColor(ctx), t.warning);
    expect(_usage(30, 30).quotaColor(ctx), t.danger);
  });

  group('SubscriptionSummaryCard', () {
    for (final (name, theme) in [
      ('light', buildObsidianLightTheme()),
      ('dark', buildObsidianTheme()),
    ]) {
      testWidgets('$name free: plan pill, minutes left, upgrade link', (
        tester,
      ) async {
        var taps = 0;
        var upgrades = 0;
        await tester.pumpWidget(
          _app(
            SubscriptionSummaryCard(
              state: SubscriptionLoaded(
                SubscriptionStatus.inactive,
                usageInfo: _usage(6, 30),
              ),
              onTap: () => taps++,
              onUpgrade: () => upgrades++,
            ),
            theme: theme,
          ),
        );

        expect(find.text('Free'), findsOneWidget);
        expect(find.text('24 min left'), findsOneWidget);
        expect(find.byType(AppProgressRing), findsOneWidget);
        expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

        await tester.tap(find.text('Upgrade to Pro'));
        await tester.tap(find.text('24 min left'));
        expect((upgrades, taps), (1, 1));
      });
    }

    testWidgets('paid: no upgrade, manage or restore actions on the card', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SubscriptionSummaryCard(
            state: SubscriptionLoaded(_pro, usageInfo: _usage(240, 600)),
            onTap: () {},
            onUpgrade: () {},
          ),
        ),
      );

      expect(find.text('Pro'), findsOneWidget);
      expect(find.text('360 min left'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('almost out: ring turns warning', (tester) async {
      await tester.pumpWidget(
        _app(
          SubscriptionSummaryCard(
            state: SubscriptionLoaded(_pro, usageInfo: _usage(270, 300)),
          ),
        ),
      );

      final ring = tester.widget<AppProgressRing>(find.byType(AppProgressRing));
      expect(ring.color, buildObsidianTheme().extension<AppTokens>()!.warning);
    });

    testWidgets('error: message and working retry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _app(
          SubscriptionSummaryCard(
            state: const SubscriptionError('offline'),
            onRetry: () => retries++,
          ),
        ),
      );

      expect(find.text("Couldn't load your subscription."), findsOneWidget);
      await tester.tap(find.byType(TextButton));
      expect(retries, 1);
    });
  });

  group('subscription detail sheet', () {
    // Holder: returning the sheet future from an async helper would await it.
    late Future<SubscriptionSheetAction?> result;

    Future<void> open(
      WidgetTester tester,
      SubscriptionStatus status, {
      UsageInfo? usage,
      String locale = 'en',
    }) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showSubscriptionDetailSheet(
                context: context,
                status: status,
                usageInfo: usage ?? _usage(6, 30),
              ),
              child: const Text('open'),
            ),
          ),
          locale: locale,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('free: ring, restore row, upgrade CTA, no manage', (
      tester,
    ) async {
      await open(tester, SubscriptionStatus.inactive);

      expect(find.byType(AppProgressRing), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Restore purchases'), findsOneWidget);
      expect(find.text('Manage subscription'), findsNothing);

      await tester.tap(find.text('Upgrade to Pro'));
      await tester.pumpAndSettle();
      expect(await result, SubscriptionSheetAction.changePlan);
    });

    testWidgets('paid: manage and restore rows, change plan CTA', (
      tester,
    ) async {
      await open(tester, _pro);

      expect(find.text('Manage subscription'), findsOneWidget);
      expect(find.text('Restore purchases'), findsOneWidget);
      expect(find.text('Change plan'), findsOneWidget);

      await tester.tap(find.text('Restore purchases'));
      await tester.pumpAndSettle();
      expect(await result, SubscriptionSheetAction.restore);
    });

    testWidgets(
      'quota block in Russian: minutes left in the ring, used of limit',
      (tester) async {
        await open(
          tester,
          SubscriptionStatus.inactive,
          usage: _usage(15, 60),
          locale: 'ru',
        );

        expect(find.text('45'), findsOneWidget);
        expect(find.text('мин осталось'), findsOneWidget);
        expect(find.text('15 из 60 мин'), findsOneWidget);
      },
    );

    testWidgets('exhausted quota shows the upgrade hint', (tester) async {
      await open(tester, SubscriptionStatus.inactive, usage: _usage(60, 60));

      expect(
        find.text(
          'Quota used for this period. Upgrade for more recording time.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('lifetime: no change plan CTA', (tester) async {
      await open(
        tester,
        const SubscriptionStatus(
          isActive: true,
          isLifetime: true,
          tier: SubscriptionTier.pro,
          period: SubscriptionPeriod.lifetime,
        ),
      );

      expect(find.text('Change plan'), findsNothing);
      expect(find.text('Manage subscription'), findsOneWidget);
    });
  });
}
