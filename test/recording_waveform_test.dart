import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/widgets/app_progress_ring.dart';
import 'package:sample/features/audio_notes/data/services/audio_recording_service.dart';
import 'package:sample/features/audio_notes/presentation/pages/recording_page.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_mic_action_button.dart';
import 'package:sample/features/audio_notes/presentation/widgets/recording/recording_waveform.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('levelFromDb', () {
    test('maps dBFS to 0..1 and clamps', () {
      expect(AudioRecordingService.levelFromDb(-160), 0);
      expect(AudioRecordingService.levelFromDb(-50), 0);
      expect(AudioRecordingService.levelFromDb(-25), 0.5);
      expect(AudioRecordingService.levelFromDb(0), 1);
      expect(AudioRecordingService.levelFromDb(3), 1);
    });
  });

  group('recordingWarningMinutes', () {
    test('silent while more than 5 minutes remain', () {
      expect(recordingWarningMinutes(0, 5400), isNull);
      expect(recordingWarningMinutes(5400 - 301, 5400), isNull);
    });

    test('warns from 5 minutes, rounding up, never 0', () {
      expect(recordingWarningMinutes(5400 - 300, 5400), 5);
      expect(recordingWarningMinutes(5400 - 61, 5400), 2);
      expect(recordingWarningMinutes(5400 - 30, 5400), 1);
      expect(recordingWarningMinutes(5400, 5400), 1);
    });

    test('a small quota warns from the start', () {
      expect(recordingWarningMinutes(0, 180), 3);
    });
  });

  group('RecordingWaveform', () {
    RecordingWaveformState state(WidgetTester tester) =>
        tester.state<RecordingWaveformState>(find.byType(RecordingWaveform));

    testWidgets('static history is right-aligned and padded with silence', (
      tester,
    ) async {
      await _pump(
        tester,
        const RecordingWaveform(
          color: Colors.indigo,
          initialLevels: [0.2, 0.9],
        ),
      );
      final history = state(tester).history;
      expect(history, hasLength(RecordingWaveform.barCount));
      expect(history.sublist(history.length - 2), [0.2, 0.9]);
      expect(history.first, 0);
    });

    testWidgets('new levels shift in from the right', (tester) async {
      final levels = StreamController<double>.broadcast();
      addTearDown(levels.close);
      await _pump(
        tester,
        RecordingWaveform(color: Colors.indigo, levels: levels.stream),
      );

      levels
        ..add(0.4)
        ..add(1.5); // clamped
      await tester.pump();

      final history = state(tester).history;
      expect(history.sublist(history.length - 2), [0.4, 1.0]);
    });

    testWidgets('stops listening in background, resumes in foreground', (
      tester,
    ) async {
      final levels = StreamController<double>.broadcast();
      addTearDown(levels.close);
      await _pump(
        tester,
        RecordingWaveform(color: Colors.indigo, levels: levels.stream),
      );
      expect(levels.hasListener, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(levels.hasListener, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(levels.hasListener, isTrue);
    });
  });

  group('RecordingMicActionButton', () {
    Widget button({double? progress}) => RecordingMicActionButton(
      color: Colors.indigo,
      iconColor: Colors.white,
      icon: Icons.mic_rounded,
      semanticLabel: 'Record',
      progress: progress,
      onPressed: () {},
    );

    testWidgets('draws the progress ring only when progress is set', (
      tester,
    ) async {
      await _pump(tester, button());
      expect(find.byType(AppProgressRing), findsNothing);

      await _pump(tester, button(progress: 0.5));
      expect(find.byType(AppProgressRing), findsOneWidget);
      expect(
        tester.widget<AppProgressRing>(find.byType(AppProgressRing)).value,
        0.5,
      );
    });
  });
}
