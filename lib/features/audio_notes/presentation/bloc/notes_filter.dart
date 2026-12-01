import 'package:equatable/equatable.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/usecases/list_audio_notes_usecase.dart';

/// The Meetings list filter row: favorites, one meeting type, any of tags.
/// The parts combine with AND.
class NotesFilter extends Equatable {
  const NotesFilter({
    this.favoritesOnly = false,
    this.meetingType,
    this.tagIds = const {},
  });

  final bool favoritesOnly;
  final MeetingType? meetingType;
  final Set<String> tagIds;

  /// "All" chip state: nothing narrows the list.
  bool get isAll => !favoritesOnly && meetingType == null && tagIds.isEmpty;

  NotesFilter toggleFavorites() => NotesFilter(
    favoritesOnly: !favoritesOnly,
    meetingType: meetingType,
    tagIds: tagIds,
  );

  /// Picking the active type again clears it.
  NotesFilter toggleType(MeetingType type) => NotesFilter(
    favoritesOnly: favoritesOnly,
    meetingType: meetingType == type ? null : type,
    tagIds: tagIds,
  );

  NotesFilter toggleTag(String id) => NotesFilter(
    favoritesOnly: favoritesOnly,
    meetingType: meetingType,
    tagIds: tagIds.contains(id) ? ({...tagIds}..remove(id)) : {...tagIds, id},
  );

  ListAudioNotesParams params({required int limit, int offset = 0}) =>
      ListAudioNotesParams(
        limit: limit,
        offset: offset,
        tagIds: tagIds.isEmpty ? null : tagIds.toList(),
        meetingType: meetingType,
        favoritesOnly: favoritesOnly,
      );

  @override
  List<Object?> get props => [favoritesOnly, meetingType, tagIds];
}
