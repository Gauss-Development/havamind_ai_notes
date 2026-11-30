import 'package:dartz/dartz.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';
import 'package:sample/features/audio_notes/domain/repositories/audio_notes_repository.dart';

class ChangeMeetingTypeParams {
  const ChangeMeetingTypeParams({required this.noteId, required this.type});

  final String noteId;
  final MeetingType type;
}

class ChangeMeetingTypeUseCase
    implements UseCase<Unit, ChangeMeetingTypeParams> {
  ChangeMeetingTypeUseCase(this._repository);

  final AudioNotesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ChangeMeetingTypeParams params) {
    return _repository.changeMeetingType(
      noteId: params.noteId,
      type: params.type,
    );
  }
}
