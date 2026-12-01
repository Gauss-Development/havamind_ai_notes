import 'package:flutter_test/flutter_test.dart';
import 'package:sample/features/audio_notes/data/models/audio_note_mapper.dart';
import 'package:sample/features/audio_notes/data/models/startup_analysis_mapper.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';

Map<String, dynamic> _analysisRow(Object? meetingSummary) => {
  'id': 'a1',
  'audio_note_id': 'n1',
  'user_id': 'u1',
  'created_at': '2026-11-29T10:00:00Z',
  'meeting_summary': meetingSummary,
};

void main() {
  group('meeting_summary', () {
    test('full jsonb maps every field', () {
      final a = StartupAnalysisMapper.fromRow(
        _analysisRow({
          'meeting_type': 'pitch',
          'title': ' Pitch to fund X ',
          'summary': 'We pitched.',
          'takeaways': ['They liked traction'],
          'topics': [
            {
              'title': 'Traction',
              'points': ['10k MAU', 'Growing 20% MoM'],
            },
          ],
          'blocks': [
            {
              'title': 'Next steps',
              'items': ['Send deck'],
            },
          ],
        }),
      );

      expect(
        a.meetingSummary,
        const MeetingSummary(
          meetingType: MeetingType.pitch,
          title: 'Pitch to fund X',
          summary: 'We pitched.',
          takeaways: ['They liked traction'],
          topics: [
            MeetingSection(
              title: 'Traction',
              items: ['10k MAU', 'Growing 20% MoM'],
            ),
          ],
          blocks: [
            MeetingSection(title: 'Next steps', items: ['Send deck']),
          ],
        ),
      );
    });

    test('partial jsonb: missing arrays → [], junk entries skipped', () {
      final a = StartupAnalysisMapper.fromRow(
        _analysisRow(
          '{"meeting_type":"weird","summary":"Short",'
          '"takeaways":["ok", 3, null, "  "],'
          '"topics":["not a map", {"title":"T"}]}',
        ),
      );

      expect(
        a.meetingSummary,
        const MeetingSummary(
          summary: 'Short',
          takeaways: ['ok'],
          topics: [MeetingSection(title: 'T', items: [])],
        ),
      );
    });

    for (final broken in <Object?>[
      null,
      '{not json',
      '[1,2]',
      42,
      <Object>[],
    ]) {
      test('broken/absent jsonb ($broken) → null', () {
        expect(
          StartupAnalysisMapper.fromRow(_analysisRow(broken)).meetingSummary,
          isNull,
        );
      });
    }

    test('legacy row without the column → null', () {
      final row = _analysisRow(null)..remove('meeting_summary');
      expect(StartupAnalysisMapper.fromRow(row).meetingSummary, isNull);
    });
  });

  group('audio_notes.meeting_type', () {
    Map<String, dynamic> noteRow(Object? type) => {
      'id': 'n1',
      'user_id': 'u1',
      'title': 't',
      'audio_path': null,
      'duration_seconds': 60,
      'status': 'completed',
      'created_at': '2026-11-29T10:00:00Z',
      'updated_at': '2026-11-29T10:00:00Z',
      'meeting_type': type,
    };

    test('known id maps, unknown/absent → null', () {
      expect(
        AudioNoteMapper.fromRow(noteRow('client_meeting')).meetingType,
        MeetingType.clientMeeting,
      );
      expect(AudioNoteMapper.fromRow(noteRow('nope')).meetingType, isNull);
      expect(AudioNoteMapper.fromRow(noteRow(null)).meetingType, isNull);
    });
  });
}
