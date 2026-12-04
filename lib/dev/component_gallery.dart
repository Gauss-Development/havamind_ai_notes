// Dev-only component gallery: renders design tokens and core widgets in both
// themes and both locales, without Supabase or sign-in.
//
//   flutter run --flavor development -t lib/dev/component_gallery.dart
//
// Each owner adds widgets to their own section file only.
import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/dev/gallery_foundation.dart';
import 'package:sample/dev/gallery_notes.dart';
import 'package:sample/dev/gallery_onboarding_demo.dart';
import 'package:sample/dev/gallery_onboarding_quiz.dart';
import 'package:sample/dev/gallery_recording.dart';
import 'package:sample/dev/gallery_subscription.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

void main() => runApp(const ComponentGallery());

class ComponentGallery extends StatefulWidget {
  const ComponentGallery({super.key});

  @override
  State<ComponentGallery> createState() => _ComponentGalleryState();
}

class _ComponentGalleryState extends State<ComponentGallery> {
  ThemeMode _mode = ThemeMode.dark;
  Locale _locale = const Locale('ru');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppLightTheme(),
      darkTheme: buildAppTheme(),
      themeMode: _mode,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Components'),
            actions: [
              IconButton(
                icon: const Icon(Icons.brightness_6_outlined),
                onPressed: () => setState(
                  () => _mode = _mode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
                ),
              ),
              TextButton(
                onPressed: () => setState(
                  () => _locale = Locale(
                    _locale.languageCode == 'ru' ? 'en' : 'ru',
                  ),
                ),
                child: Text(_locale.languageCode.toUpperCase()),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...foundationGallery(context),
              ...notesGallery(context),
              ...recordingGallery(context),
              ...subscriptionGallery(context),
              ...onboardingQuizGallery(context),
              ...onboardingDemoGallery(context),
            ],
          ),
        ),
      ),
    );
  }
}
