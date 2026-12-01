// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notes_search_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$NotesSearchState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(String query) loading,
    required TResult Function(String query, List<NoteSearchHit> hits) results,
    required TResult Function(String query, String message) failure,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(String query)? loading,
    TResult? Function(String query, List<NoteSearchHit> hits)? results,
    TResult? Function(String query, String message)? failure,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String query)? loading,
    TResult Function(String query, List<NoteSearchHit> hits)? results,
    TResult Function(String query, String message)? failure,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotesSearchIdle value) idle,
    required TResult Function(NotesSearchLoading value) loading,
    required TResult Function(NotesSearchResults value) results,
    required TResult Function(NotesSearchFailure value) failure,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotesSearchIdle value)? idle,
    TResult? Function(NotesSearchLoading value)? loading,
    TResult? Function(NotesSearchResults value)? results,
    TResult? Function(NotesSearchFailure value)? failure,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotesSearchIdle value)? idle,
    TResult Function(NotesSearchLoading value)? loading,
    TResult Function(NotesSearchResults value)? results,
    TResult Function(NotesSearchFailure value)? failure,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotesSearchStateCopyWith<$Res> {
  factory $NotesSearchStateCopyWith(
    NotesSearchState value,
    $Res Function(NotesSearchState) then,
  ) = _$NotesSearchStateCopyWithImpl<$Res, NotesSearchState>;
}

/// @nodoc
class _$NotesSearchStateCopyWithImpl<$Res, $Val extends NotesSearchState>
    implements $NotesSearchStateCopyWith<$Res> {
  _$NotesSearchStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$NotesSearchIdleImplCopyWith<$Res> {
  factory _$$NotesSearchIdleImplCopyWith(
    _$NotesSearchIdleImpl value,
    $Res Function(_$NotesSearchIdleImpl) then,
  ) = __$$NotesSearchIdleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$NotesSearchIdleImplCopyWithImpl<$Res>
    extends _$NotesSearchStateCopyWithImpl<$Res, _$NotesSearchIdleImpl>
    implements _$$NotesSearchIdleImplCopyWith<$Res> {
  __$$NotesSearchIdleImplCopyWithImpl(
    _$NotesSearchIdleImpl _value,
    $Res Function(_$NotesSearchIdleImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$NotesSearchIdleImpl implements NotesSearchIdle {
  const _$NotesSearchIdleImpl();

  @override
  String toString() {
    return 'NotesSearchState.idle()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$NotesSearchIdleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(String query) loading,
    required TResult Function(String query, List<NoteSearchHit> hits) results,
    required TResult Function(String query, String message) failure,
  }) {
    return idle();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(String query)? loading,
    TResult? Function(String query, List<NoteSearchHit> hits)? results,
    TResult? Function(String query, String message)? failure,
  }) {
    return idle?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String query)? loading,
    TResult Function(String query, List<NoteSearchHit> hits)? results,
    TResult Function(String query, String message)? failure,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotesSearchIdle value) idle,
    required TResult Function(NotesSearchLoading value) loading,
    required TResult Function(NotesSearchResults value) results,
    required TResult Function(NotesSearchFailure value) failure,
  }) {
    return idle(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotesSearchIdle value)? idle,
    TResult? Function(NotesSearchLoading value)? loading,
    TResult? Function(NotesSearchResults value)? results,
    TResult? Function(NotesSearchFailure value)? failure,
  }) {
    return idle?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotesSearchIdle value)? idle,
    TResult Function(NotesSearchLoading value)? loading,
    TResult Function(NotesSearchResults value)? results,
    TResult Function(NotesSearchFailure value)? failure,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle(this);
    }
    return orElse();
  }
}

abstract class NotesSearchIdle implements NotesSearchState {
  const factory NotesSearchIdle() = _$NotesSearchIdleImpl;
}

/// @nodoc
abstract class _$$NotesSearchLoadingImplCopyWith<$Res> {
  factory _$$NotesSearchLoadingImplCopyWith(
    _$NotesSearchLoadingImpl value,
    $Res Function(_$NotesSearchLoadingImpl) then,
  ) = __$$NotesSearchLoadingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String query});
}

/// @nodoc
class __$$NotesSearchLoadingImplCopyWithImpl<$Res>
    extends _$NotesSearchStateCopyWithImpl<$Res, _$NotesSearchLoadingImpl>
    implements _$$NotesSearchLoadingImplCopyWith<$Res> {
  __$$NotesSearchLoadingImplCopyWithImpl(
    _$NotesSearchLoadingImpl _value,
    $Res Function(_$NotesSearchLoadingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? query = null}) {
    return _then(
      _$NotesSearchLoadingImpl(
        null == query
            ? _value.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$NotesSearchLoadingImpl implements NotesSearchLoading {
  const _$NotesSearchLoadingImpl(this.query);

  @override
  final String query;

  @override
  String toString() {
    return 'NotesSearchState.loading(query: $query)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotesSearchLoadingImpl &&
            (identical(other.query, query) || other.query == query));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotesSearchLoadingImplCopyWith<_$NotesSearchLoadingImpl> get copyWith =>
      __$$NotesSearchLoadingImplCopyWithImpl<_$NotesSearchLoadingImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(String query) loading,
    required TResult Function(String query, List<NoteSearchHit> hits) results,
    required TResult Function(String query, String message) failure,
  }) {
    return loading(query);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(String query)? loading,
    TResult? Function(String query, List<NoteSearchHit> hits)? results,
    TResult? Function(String query, String message)? failure,
  }) {
    return loading?.call(query);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String query)? loading,
    TResult Function(String query, List<NoteSearchHit> hits)? results,
    TResult Function(String query, String message)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(query);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotesSearchIdle value) idle,
    required TResult Function(NotesSearchLoading value) loading,
    required TResult Function(NotesSearchResults value) results,
    required TResult Function(NotesSearchFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotesSearchIdle value)? idle,
    TResult? Function(NotesSearchLoading value)? loading,
    TResult? Function(NotesSearchResults value)? results,
    TResult? Function(NotesSearchFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotesSearchIdle value)? idle,
    TResult Function(NotesSearchLoading value)? loading,
    TResult Function(NotesSearchResults value)? results,
    TResult Function(NotesSearchFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class NotesSearchLoading implements NotesSearchState {
  const factory NotesSearchLoading(final String query) =
      _$NotesSearchLoadingImpl;

  String get query;

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotesSearchLoadingImplCopyWith<_$NotesSearchLoadingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotesSearchResultsImplCopyWith<$Res> {
  factory _$$NotesSearchResultsImplCopyWith(
    _$NotesSearchResultsImpl value,
    $Res Function(_$NotesSearchResultsImpl) then,
  ) = __$$NotesSearchResultsImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String query, List<NoteSearchHit> hits});
}

/// @nodoc
class __$$NotesSearchResultsImplCopyWithImpl<$Res>
    extends _$NotesSearchStateCopyWithImpl<$Res, _$NotesSearchResultsImpl>
    implements _$$NotesSearchResultsImplCopyWith<$Res> {
  __$$NotesSearchResultsImplCopyWithImpl(
    _$NotesSearchResultsImpl _value,
    $Res Function(_$NotesSearchResultsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? query = null, Object? hits = null}) {
    return _then(
      _$NotesSearchResultsImpl(
        null == query
            ? _value.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
        null == hits
            ? _value._hits
            : hits // ignore: cast_nullable_to_non_nullable
                  as List<NoteSearchHit>,
      ),
    );
  }
}

/// @nodoc

class _$NotesSearchResultsImpl implements NotesSearchResults {
  const _$NotesSearchResultsImpl(this.query, final List<NoteSearchHit> hits)
    : _hits = hits;

  @override
  final String query;
  final List<NoteSearchHit> _hits;
  @override
  List<NoteSearchHit> get hits {
    if (_hits is EqualUnmodifiableListView) return _hits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_hits);
  }

  @override
  String toString() {
    return 'NotesSearchState.results(query: $query, hits: $hits)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotesSearchResultsImpl &&
            (identical(other.query, query) || other.query == query) &&
            const DeepCollectionEquality().equals(other._hits, _hits));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    query,
    const DeepCollectionEquality().hash(_hits),
  );

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotesSearchResultsImplCopyWith<_$NotesSearchResultsImpl> get copyWith =>
      __$$NotesSearchResultsImplCopyWithImpl<_$NotesSearchResultsImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(String query) loading,
    required TResult Function(String query, List<NoteSearchHit> hits) results,
    required TResult Function(String query, String message) failure,
  }) {
    return results(query, hits);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(String query)? loading,
    TResult? Function(String query, List<NoteSearchHit> hits)? results,
    TResult? Function(String query, String message)? failure,
  }) {
    return results?.call(query, hits);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String query)? loading,
    TResult Function(String query, List<NoteSearchHit> hits)? results,
    TResult Function(String query, String message)? failure,
    required TResult orElse(),
  }) {
    if (results != null) {
      return results(query, hits);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotesSearchIdle value) idle,
    required TResult Function(NotesSearchLoading value) loading,
    required TResult Function(NotesSearchResults value) results,
    required TResult Function(NotesSearchFailure value) failure,
  }) {
    return results(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotesSearchIdle value)? idle,
    TResult? Function(NotesSearchLoading value)? loading,
    TResult? Function(NotesSearchResults value)? results,
    TResult? Function(NotesSearchFailure value)? failure,
  }) {
    return results?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotesSearchIdle value)? idle,
    TResult Function(NotesSearchLoading value)? loading,
    TResult Function(NotesSearchResults value)? results,
    TResult Function(NotesSearchFailure value)? failure,
    required TResult orElse(),
  }) {
    if (results != null) {
      return results(this);
    }
    return orElse();
  }
}

abstract class NotesSearchResults implements NotesSearchState {
  const factory NotesSearchResults(
    final String query,
    final List<NoteSearchHit> hits,
  ) = _$NotesSearchResultsImpl;

  String get query;
  List<NoteSearchHit> get hits;

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotesSearchResultsImplCopyWith<_$NotesSearchResultsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotesSearchFailureImplCopyWith<$Res> {
  factory _$$NotesSearchFailureImplCopyWith(
    _$NotesSearchFailureImpl value,
    $Res Function(_$NotesSearchFailureImpl) then,
  ) = __$$NotesSearchFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String query, String message});
}

/// @nodoc
class __$$NotesSearchFailureImplCopyWithImpl<$Res>
    extends _$NotesSearchStateCopyWithImpl<$Res, _$NotesSearchFailureImpl>
    implements _$$NotesSearchFailureImplCopyWith<$Res> {
  __$$NotesSearchFailureImplCopyWithImpl(
    _$NotesSearchFailureImpl _value,
    $Res Function(_$NotesSearchFailureImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? query = null, Object? message = null}) {
    return _then(
      _$NotesSearchFailureImpl(
        null == query
            ? _value.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
        null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$NotesSearchFailureImpl implements NotesSearchFailure {
  const _$NotesSearchFailureImpl(this.query, this.message);

  @override
  final String query;
  @override
  final String message;

  @override
  String toString() {
    return 'NotesSearchState.failure(query: $query, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotesSearchFailureImpl &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query, message);

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotesSearchFailureImplCopyWith<_$NotesSearchFailureImpl> get copyWith =>
      __$$NotesSearchFailureImplCopyWithImpl<_$NotesSearchFailureImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() idle,
    required TResult Function(String query) loading,
    required TResult Function(String query, List<NoteSearchHit> hits) results,
    required TResult Function(String query, String message) failure,
  }) {
    return failure(query, message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? idle,
    TResult? Function(String query)? loading,
    TResult? Function(String query, List<NoteSearchHit> hits)? results,
    TResult? Function(String query, String message)? failure,
  }) {
    return failure?.call(query, message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? idle,
    TResult Function(String query)? loading,
    TResult Function(String query, List<NoteSearchHit> hits)? results,
    TResult Function(String query, String message)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(query, message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotesSearchIdle value) idle,
    required TResult Function(NotesSearchLoading value) loading,
    required TResult Function(NotesSearchResults value) results,
    required TResult Function(NotesSearchFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotesSearchIdle value)? idle,
    TResult? Function(NotesSearchLoading value)? loading,
    TResult? Function(NotesSearchResults value)? results,
    TResult? Function(NotesSearchFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotesSearchIdle value)? idle,
    TResult Function(NotesSearchLoading value)? loading,
    TResult Function(NotesSearchResults value)? results,
    TResult Function(NotesSearchFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class NotesSearchFailure implements NotesSearchState {
  const factory NotesSearchFailure(final String query, final String message) =
      _$NotesSearchFailureImpl;

  String get query;
  String get message;

  /// Create a copy of NotesSearchState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotesSearchFailureImplCopyWith<_$NotesSearchFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
