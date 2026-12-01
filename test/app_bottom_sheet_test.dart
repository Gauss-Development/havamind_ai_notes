import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/theme/obsidian_theme.dart';
import 'package:sample/core/widgets/app_bottom_sheet.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

void main() {
  Future<void> openSheet(WidgetTester tester, Locale locale) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildObsidianTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  showEditBottomSheet(context: context, title: 'Title'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('edit sheet defaults are localized in Russian', (tester) async {
    await openSheet(tester, const Locale('ru'));

    expect(find.text('Сохранить'), findsOneWidget);
    expect(find.text('Отмена'), findsOneWidget);
    expect(find.text('Введите текст'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('edit sheet defaults are localized in English', (tester) async {
    await openSheet(tester, const Locale('en'));

    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Enter text'), findsOneWidget);
  });
}
