import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/presentation/widgets/usage_circular_indicator.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

UsageInfo _usage(int usedMinutes) => UsageInfo(
  usedSeconds: usedMinutes * 60,
  limitSeconds: 60 * 60,
  tier: SubscriptionTier.free,
  periodStart: DateTime.utc(2026),
  periodEnd: DateTime.utc(2026, 2),
);

Future<void> _pump(WidgetTester tester, String locale, UsageInfo usage) =>
    tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: UsageCircularIndicator(usageInfo: usage)),
      ),
    );

void main() {
  testWidgets('renders Russian quota text with plurals', (tester) async {
    await _pump(tester, 'ru', _usage(15));
    expect(find.text('45'), findsOneWidget);
    expect(find.text('мин осталось'), findsOneWidget);
    expect(find.text('15 из 60 мин'), findsOneWidget);
    expect(
      find.text('Free · осталось 45 минут в этом периоде'),
      findsOneWidget,
    );
  });

  testWidgets('exhausted quota shows the upgrade hint', (tester) async {
    await _pump(tester, 'en', _usage(60));
    expect(
      find.text('Quota used for this period. Upgrade for more recording time.'),
      findsOneWidget,
    );
  });
}
