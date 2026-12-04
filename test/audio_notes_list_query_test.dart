import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sample/features/audio_notes/data/datasources/audio_notes_remote_data_source.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Unsigned JWT: the client only decodes it locally, nothing verifies it.
String _jwt(String sub) {
  String part(Map<String, Object> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  final exp =
      DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch ~/
      1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': sub, 'exp': exp, 'role': 'authenticated'})}.sig';
}

void main() {
  late List<Uri> requests;
  late AudioNotesRemoteDataSource source;

  setUp(() async {
    requests = [];
    final client = SupabaseClient(
      'https://example.supabase.co',
      'anon',
      httpClient: MockClient((req) async {
        requests.add(req.url);
        return http.Response(
          '[]',
          200,
          headers: {'content-type': 'application/json'},
          request: req, // postgrest reads response.request
        );
      }),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final token = _jwt('user-1');
    await client.auth.recoverSession(
      jsonEncode({
        'access_token': token,
        'token_type': 'bearer',
        'expires_in': 86400,
        'expires_at':
            DateTime.now()
                .add(const Duration(days: 1))
                .millisecondsSinceEpoch ~/
            1000,
        'refresh_token': 'r',
        'user': {
          'id': 'user-1',
          'aud': 'authenticated',
          'created_at': '2026-01-01T00:00:00Z',
          'app_metadata': <String, Object>{},
          'user_metadata': <String, Object>{},
        },
      }),
    );
    addTearDown(client.dispose);
    source = AudioNotesRemoteDataSource(client);
  });

  Uri listRequest() =>
      requests.singleWhere((u) => u.path.endsWith('/audio_notes'));

  test(
    'tag filter is one request: inner embed filtered to the picked tags',
    () async {
      await source.listForCurrentUser(tagIds: ['t1', 't2']);

      expect(requests.where((u) => u.path.endsWith('/note_tags')), isEmpty);
      final q = listRequest().queryParameters;
      expect(q['select'], contains('note_tags!inner(tag_id)'));
      expect(q['note_tags.tag_id'], 'in.("t1","t2")');
      expect(q['user_id'], 'eq.user-1');
    },
  );

  test('no tags: no note_tags embed', () async {
    await source.listForCurrentUser();

    final q = listRequest().queryParameters;
    expect(q['select'], isNot(contains('note_tags')));
    expect(q.containsKey('note_tags.tag_id'), isFalse);
  });

  test('favorites, tags, type and paging combine on audio_notes', () async {
    await source.listForCurrentUser(
      tagIds: ['t1'],
      favoritesOnly: true,
      meetingType: MeetingType.pitch,
      offset: 20,
    );

    final q = listRequest().queryParameters;
    expect(q['select'], contains('favorites!inner(audio_note_id)'));
    expect(q['select'], contains('note_tags!inner(tag_id)'));
    expect(q['meeting_type'], 'eq.pitch');
    expect(q['offset'], '20');
    expect(q['limit'], '20');
  });
}
