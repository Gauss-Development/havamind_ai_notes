import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sample/features/audio_notes/domain/entities/note_search_hit.dart';
import 'package:sample/features/audio_notes/domain/usecases/search_notes_usecase.dart';

part 'notes_search_cubit.freezed.dart';

@freezed
class NotesSearchState with _$NotesSearchState {
  /// No query: the screen shows the regular list.
  const factory NotesSearchState.idle() = NotesSearchIdle;
  const factory NotesSearchState.loading(String query) = NotesSearchLoading;
  const factory NotesSearchState.results(
    String query,
    List<NoteSearchHit> hits,
  ) = NotesSearchResults;
  const factory NotesSearchState.failure(String query, String message) =
      NotesSearchFailure;
}

/// Full-text search over titles and transcripts. Callers debounce; a reply
/// to a query that has been replaced meanwhile is dropped.
class NotesSearchCubit extends Cubit<NotesSearchState> {
  NotesSearchCubit(this._searchNotes) : super(const NotesSearchState.idle());

  final SearchNotesUseCase _searchNotes;
  int _seq = 0;

  Future<void> search(String query) async {
    final q = query.trim();
    final seq = ++_seq;
    if (q.isEmpty) {
      emit(const NotesSearchState.idle());
      return;
    }

    emit(NotesSearchState.loading(q));
    final result = await _searchNotes(SearchNotesParams(query: q));
    if (seq != _seq || isClosed) return;
    emit(
      result.fold(
        (f) => NotesSearchState.failure(q, f.message),
        (hits) => NotesSearchState.results(q, hits),
      ),
    );
  }

  /// Reruns the active query (retry, or after a note changed).
  Future<void> retry() => switch (state) {
    NotesSearchLoading(:final query) ||
    NotesSearchResults(:final query) ||
    NotesSearchFailure(:final query) => search(query),
    _ => Future.value(),
  };
}
