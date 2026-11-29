import 'dart:convert';

import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/entities/startup_analysis.dart';

class StartupAnalysisMapper {
  static StartupAnalysis fromRow(Map<String, dynamic> row) {
    return StartupAnalysis(
      id: row['id'] as String,
      audioNoteId: row['audio_note_id'] as String,
      userId: row['user_id'] as String,
      shortSummary: row['short_summary'] as String?,
      startupTitle: row['startup_title'] as String?,
      problem: row['problem'] as String?,
      solution: row['solution'] as String?,
      targetAudience: row['target_audience'] as String?,
      businessModel: row['business_model'] as String?,
      keyMetrics: row['key_metrics'] as String?,
      advantages: row['advantages'] as String?,
      risksGaps: row['risks_gaps'] as String?,
      followUpQuestions: _parseQuestions(row['follow_up_questions']),
      marketPotentialScore: (row['market_potential_score'] as num?)?.toInt(),
      technicalComplexityScore: (row['technical_complexity_score'] as num?)
          ?.toInt(),
      createdAt: DateTime.parse(row['created_at'] as String),
      meetingSummary: parseMeetingSummary(row['meeting_summary']),
    );
  }

  /// Tolerant: anything that is not a JSON object → null; missing arrays → [];
  /// non-string list entries and malformed sections are skipped.
  static MeetingSummary? parseMeetingSummary(dynamic value) {
    if (value is String) {
      try {
        value = jsonDecode(value);
      } catch (_) {
        return null;
      }
    }
    if (value is! Map) return null;
    return MeetingSummary(
      meetingType: MeetingType.fromId(value['meeting_type']),
      title: _str(value['title']),
      summary: _str(value['summary']),
      takeaways: _strings(value['takeaways']),
      topics: _sections(value['topics'], 'points'),
      blocks: _sections(value['blocks'], 'items'),
    );
  }

  static String _str(dynamic v) => v is String ? v.trim() : '';

  static List<String> _strings(dynamic v) => v is List
      ? [
          for (final e in v)
            if (e is String && e.trim().isNotEmpty) e.trim(),
        ]
      : const [];

  static List<MeetingSection> _sections(dynamic v, String itemsKey) => v is List
      ? [
          for (final e in v)
            if (e is Map)
              MeetingSection(
                title: _str(e['title']),
                items: _strings(e[itemsKey]),
              ),
        ]
      : const [];

  static List<String>? _parseQuestions(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    return null;
  }
}
