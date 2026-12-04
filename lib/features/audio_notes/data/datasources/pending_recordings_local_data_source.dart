import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A meeting take left on this device: the app was killed, or the user
/// left while the upload was failing.
class PendingRecording {
  const PendingRecording({
    required this.path,
    required this.createdAt,
    required this.templateId,
    required this.durationSeconds,
  });

  final String path;
  final DateTime createdAt;
  final String templateId;

  /// From the file's moov → mvhd; null when there is no moov.
  final int? durationSeconds;

  /// Cut off mid-recording (app killed before stop): the recorder writes
  /// moov only on stop, so the file can't be played or transcribed.
  bool get isDamaged => (durationSeconds ?? 0) == 0;
}

/// Labels meeting takes on disk so an upload that never happened can be
/// offered again after a restart.
///
/// RecordingBloc labels each take with `<uuid>.json` next to `<uuid>.m4a`.
/// Plan-refinement takes share the folder but get no label, so they are
/// never offered as meetings.
class PendingRecordingsLocalDataSource {
  PendingRecordingsLocalDataSource({
    required Future<Directory> Function() recordingsDir,
    required String? Function() currentUserId,
  }) : _recordingsDir = recordingsDir,
       _currentUserId = currentUserId;

  final Future<Directory> Function() _recordingsDir;
  final String? Function() _currentUserId;

  /// Paths a live recorder or an upload holds, counted per holder. Lives
  /// in memory: neither survives the process, so after a restart every
  /// labelled take is pending.
  final _busy = <String, int>{};

  static String labelPath(String audioPath) =>
      '${audioPath.substring(0, audioPath.lastIndexOf('.'))}.json';

  /// Labels a new take before recording starts and holds it until
  /// [release].
  Future<void> register(String path, {required String templateId}) async {
    hold(path);
    final userId = _currentUserId();
    if (userId == null) return;
    await File(labelPath(path)).writeAsString(
      jsonEncode({
        'userId': userId,
        'templateId': templateId,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  void hold(String path) => _busy[path] = (_busy[path] ?? 0) + 1;

  void release(String path) {
    final n = (_busy[path] ?? 0) - 1;
    if (n > 0) {
      _busy[path] = n;
    } else {
      _busy.remove(path);
    }
  }

  /// The current user's labelled takes nobody holds, newest first.
  Future<List<PendingRecording>> list() async {
    final userId = _currentUserId();
    final dir = await _recordingsDir();
    if (userId == null || !await dir.exists()) return const [];

    final found = <PendingRecording>[];
    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      // register() holds the path before writing the label, so a label
      // seen here belongs to a held take if one is recording.
      final audioPath =
          '${entity.path.substring(0, entity.path.length - 5)}'
          '.m4a';
      if (_busy.containsKey(audioPath)) continue;
      try {
        final label =
            jsonDecode(await entity.readAsString()) as Map<String, dynamic>;
        if (label['userId'] != userId) continue;
        final audio = File(audioPath);
        if (!await audio.exists()) {
          await entity.delete();
          continue;
        }
        found.add(
          PendingRecording(
            path: audioPath,
            createdAt: DateTime.parse(label['createdAt'] as String),
            templateId: label['templateId'] as String,
            durationSeconds: await readMp4DurationSeconds(audio),
          ),
        );
      } catch (_) {
        // Unreadable label: leave the take alone rather than guess.
      }
    }
    // A take may have started while we were reading.
    found
      ..removeWhere((r) => _busy.containsKey(r.path))
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return found;
  }

  /// Deletes the take and its label.
  Future<void> discard(String path) async {
    for (final f in [File(path), File(labelPath(path))]) {
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}

/// Length of an MP4/M4A file from moov → mvhd (same reading as the
/// server's mp4_duration.ts), or null when the file has no readable moov.
/// Reads box headers only, never the whole file.
Future<int?> readMp4DurationSeconds(File file) async {
  final raf = await file.open();
  try {
    final length = await raf.length();
    final moov = await _findBox(raf, 0, length, 'moov');
    if (moov == null) return null;
    final mvhd = await _findBox(raf, moov.$1, moov.$2, 'mvhd');
    if (mvhd == null) return null;
    await raf.setPosition(mvhd.$1);
    final b = await raf.read(32);
    if (b.isEmpty) return null;
    final d = ByteData.sublistView(b);
    final v1 = b[0] == 1;
    if (b.length < (v1 ? 32 : 20)) return null;
    final timescale = d.getUint32(v1 ? 20 : 12);
    final duration = v1 ? d.getUint64(24) : d.getUint32(16);
    if (timescale == 0) return null;
    return (duration / timescale).round();
  } finally {
    await raf.close();
  }
}

/// Payload range of the first [type] box among the boxes in [start, end).
Future<(int, int)?> _findBox(
  RandomAccessFile raf,
  int start,
  int end,
  String type,
) async {
  var pos = start;
  while (pos + 8 <= end) {
    await raf.setPosition(pos);
    final h = await raf.read(16);
    if (h.length < 8) return null;
    final d = ByteData.sublistView(h);
    var size = d.getUint32(0);
    var header = 8;
    if (size == 1) {
      if (h.length < 16) return null;
      size = d.getUint64(8);
      header = 16;
    } else if (size == 0) {
      size = end - pos;
    }
    if (size < header) return null;
    final boxEnd = pos + size < end ? pos + size : end;
    if (String.fromCharCodes(h, 4, 8) == type) return (pos + header, boxEnd);
    pos = boxEnd;
  }
  return null;
}
