import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sample/features/audio_notes/domain/entities/audio_note.dart';
import 'package:sample/features/audio_notes/domain/usecases/list_audio_notes_usecase.dart';
import 'package:sample/features/audio_notes/presentation/bloc/notes_filter.dart';

export 'package:sample/features/audio_notes/presentation/bloc/notes_filter.dart';

part 'audio_notes_list_bloc.freezed.dart';

@freezed
class AudioNotesListEvent with _$AudioNotesListEvent {
  const factory AudioNotesListEvent.started() = _ListStarted;
  const factory AudioNotesListEvent.refreshed() = _ListRefreshed;
  const factory AudioNotesListEvent.loadMore() = _ListLoadMore;
  const factory AudioNotesListEvent.filterChanged(NotesFilter filter) =
      _FilterChanged;
}

@freezed
class AudioNotesListState with _$AudioNotesListState {
  const factory AudioNotesListState.initial() = _Initial;
  const factory AudioNotesListState.loading() = _Loading;
  const factory AudioNotesListState.loaded(
    List<AudioNote> notes, {
    @Default(false) bool hasReachedEnd,
    @Default(false) bool isLoadingMore,
  }) = _Loaded;
  const factory AudioNotesListState.failure(String message) = _Failure;
}

class AudioNotesListBloc
    extends Bloc<AudioNotesListEvent, AudioNotesListState> {
  AudioNotesListBloc({required ListAudioNotesUseCase listAudioNotes})
    : _listAudioNotes = listAudioNotes,
      super(const AudioNotesListState.initial()) {
    on<_ListStarted>(_onStarted);
    on<_ListRefreshed>(_onRefreshed);
    on<_ListLoadMore>(_onLoadMore);
    on<_FilterChanged>(_onFilterChanged);
  }

  static const _pageSize = 20;
  final ListAudioNotesUseCase _listAudioNotes;
  NotesFilter _filter = const NotesFilter();

  Future<void> _onStarted(
    _ListStarted event,
    Emitter<AudioNotesListState> emit,
  ) async {
    emit(const AudioNotesListState.loading());
    final result = await _listAudioNotes(_filter.params(limit: _pageSize));
    result.fold(
      (f) => emit(AudioNotesListState.failure(f.message)),
      (notes) => emit(
        AudioNotesListState.loaded(
          notes,
          hasReachedEnd: notes.length < _pageSize,
        ),
      ),
    );
  }

  Future<void> _onRefreshed(
    _ListRefreshed event,
    Emitter<AudioNotesListState> emit,
  ) async {
    // Reload everything already paged in, so returning from a note deep in
    // the list keeps the user's place instead of cutting back to page one.
    final current = state;
    final limit = current is _Loaded
        ? max(_pageSize, current.notes.length)
        : _pageSize;
    final result = await _listAudioNotes(_filter.params(limit: limit));
    result.fold(
      (f) => emit(AudioNotesListState.failure(f.message)),
      (notes) => emit(
        AudioNotesListState.loaded(notes, hasReachedEnd: notes.length < limit),
      ),
    );
  }

  Future<void> _onLoadMore(
    _ListLoadMore event,
    Emitter<AudioNotesListState> emit,
  ) async {
    final current = state;
    if (current is! _Loaded || current.hasReachedEnd || current.isLoadingMore) {
      return;
    }

    final loading = current.copyWith(isLoadingMore: true);
    emit(loading);
    final result = await _listAudioNotes(
      _filter.params(limit: _pageSize, offset: current.notes.length),
    );
    // A refresh or filter change landed meanwhile: this page is stale.
    if (!identical(state, loading)) return;
    result.fold((f) => emit(current), (newNotes) {
      // Offset paging shifts when a note is added on top, so the next page
      // can repeat the last row of the previous one.
      final seen = {for (final n in current.notes) n.id};
      emit(
        AudioNotesListState.loaded([
          ...current.notes,
          ...newNotes.where((n) => seen.add(n.id)),
        ], hasReachedEnd: newNotes.length < _pageSize),
      );
    });
  }

  Future<void> _onFilterChanged(
    _FilterChanged event,
    Emitter<AudioNotesListState> emit,
  ) async {
    _filter = event.filter;
    emit(const AudioNotesListState.loading());
    final result = await _listAudioNotes(_filter.params(limit: _pageSize));
    result.fold(
      (f) => emit(AudioNotesListState.failure(f.message)),
      (notes) => emit(
        AudioNotesListState.loaded(
          notes,
          hasReachedEnd: notes.length < _pageSize,
        ),
      ),
    );
  }
}
