import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/features/audio_notes/presentation/bloc/audio_notes_list_bloc.dart';
import 'package:sample/features/audio_notes/presentation/pages/note_detail_page.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/features/tags/presentation/bloc/tags_cubit.dart';

/// Pushes the note detail with the dashboard's favorites and tags, then
/// refreshes both lists (the note may be renamed, retagged or deleted).
Future<void> openNoteDetail(BuildContext context, String noteId) async {
  final notesBloc = context.read<AudioNotesListBloc>();
  final favBloc = context.read<FavoritesBloc>();
  final tagsCubit = context.read<TagsCubit>();

  await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<FavoritesBloc>.value(value: favBloc),
          BlocProvider<TagsCubit>.value(value: tagsCubit),
        ],
        child: NoteDetailPage(noteId: noteId),
      ),
    ),
  );
  if (!context.mounted) return;
  notesBloc.add(const AudioNotesListEvent.refreshed());
  favBloc.add(const FavoritesEvent.refreshed());
}
