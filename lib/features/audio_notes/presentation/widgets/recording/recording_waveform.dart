import 'dart:async';

import 'package:flutter/material.dart';

/// Live waveform: recent microphone levels as bars, newest on the right.
///
/// Levels (0..1) arrive on [levels]; the widget keeps the last [barCount]
/// of them and repaints only its own [CustomPaint] (no widget rebuilds per
/// sample). With no new levels (paused, idle) the bars simply stay put.
///
/// While the app is in the background the subscription is cancelled, so
/// the recorder plugin stops polling the mic level (it only polls while the
/// stream has a listener). Recording itself is unaffected.
class RecordingWaveform extends StatefulWidget {
  const RecordingWaveform({
    super.key,
    required this.color,
    this.levels,
    this.initialLevels = const [],
  });

  final Color color;
  final Stream<double>? levels;

  /// Seed history, oldest first (e.g. a static gallery preview).
  final List<double> initialLevels;

  static const int barCount = 40;
  static const double height = 88;

  @override
  State<RecordingWaveform> createState() => RecordingWaveformState();
}

@visibleForTesting
class RecordingWaveformState extends State<RecordingWaveform>
    with WidgetsBindingObserver {
  final _history = _LevelHistory(RecordingWaveform.barCount);
  StreamSubscription<double>? _sub;

  @visibleForTesting
  List<double> get history => List.unmodifiable(_history.values);

  @override
  void initState() {
    super.initState();
    _history.seed(widget.initialLevels);
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant RecordingWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levels != widget.levels) {
      _unsubscribe();
      _subscribe();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _subscribe();
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _unsubscribe();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  void _subscribe() {
    if (_sub != null) return;
    _sub = widget.levels?.listen(_history.add);
  }

  void _unsubscribe() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _unsubscribe();
    _history.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: RecordingWaveform.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _WaveformPainter(history: _history, color: widget.color),
        ),
      ),
    );
  }
}

/// Fixed-size level buffer that notifies the painter on every sample.
class _LevelHistory extends ChangeNotifier {
  _LevelHistory(int length) : values = List.filled(length, 0.0, growable: true);

  final List<double> values;

  void seed(List<double> levels) {
    for (final level in levels.skip(
      (levels.length - values.length).clamp(0, levels.length),
    )) {
      _push(level);
    }
  }

  void add(double level) {
    _push(level);
    notifyListeners();
  }

  void _push(double level) {
    values
      ..removeAt(0)
      ..add(level.clamp(0.0, 1.0));
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({required this.history, required this.color})
    : super(repaint: history);

  final _LevelHistory history;
  final Color color;

  static const _gapRatio = 0.6; // gap width relative to bar width
  static const _minBar = 4.0; // silence still shows a dot row

  @override
  void paint(Canvas canvas, Size size) {
    final levels = history.values;
    final n = levels.length;
    final barWidth = size.width / (n + (n - 1) * _gapRatio);
    final step = barWidth * (1 + _gapRatio);
    final centerY = size.height / 2;
    final paint = Paint();
    final radius = Radius.circular(barWidth / 2);

    for (var i = 0; i < n; i++) {
      // Older bars fade out toward the left.
      paint.color = color.withValues(alpha: 0.25 + 0.75 * (i + 1) / n);
      final h = _minBar + (size.height - _minBar) * levels[i];
      final left = i * step;
      canvas.drawRRect(
        RRect.fromLTRBR(
          left,
          centerY - h / 2,
          left + barWidth,
          centerY + h / 2,
          radius,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.color != color || old.history != history;
}
