// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recording_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecordingEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecordingEventCopyWith<$Res> {
  factory $RecordingEventCopyWith(
    RecordingEvent value,
    $Res Function(RecordingEvent) then,
  ) = _$RecordingEventCopyWithImpl<$Res, RecordingEvent>;
}

/// @nodoc
class _$RecordingEventCopyWithImpl<$Res, $Val extends RecordingEvent>
    implements $RecordingEventCopyWith<$Res> {
  _$RecordingEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$OpenedImplCopyWith<$Res> {
  factory _$$OpenedImplCopyWith(
    _$OpenedImpl value,
    $Res Function(_$OpenedImpl) then,
  ) = __$$OpenedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$OpenedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$OpenedImpl>
    implements _$$OpenedImplCopyWith<$Res> {
  __$$OpenedImplCopyWithImpl(
    _$OpenedImpl _value,
    $Res Function(_$OpenedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$OpenedImpl with DiagnosticableTreeMixin implements _Opened {
  const _$OpenedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.opened()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.opened'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$OpenedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return opened();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return opened?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (opened != null) {
      return opened();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return opened(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return opened?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (opened != null) {
      return opened(this);
    }
    return orElse();
  }
}

abstract class _Opened implements RecordingEvent {
  const factory _Opened() = _$OpenedImpl;
}

/// @nodoc
abstract class _$$StartPressedImplCopyWith<$Res> {
  factory _$$StartPressedImplCopyWith(
    _$StartPressedImpl value,
    $Res Function(_$StartPressedImpl) then,
  ) = __$$StartPressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$StartPressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$StartPressedImpl>
    implements _$$StartPressedImplCopyWith<$Res> {
  __$$StartPressedImplCopyWithImpl(
    _$StartPressedImpl _value,
    $Res Function(_$StartPressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$StartPressedImpl with DiagnosticableTreeMixin implements _StartPressed {
  const _$StartPressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.startPressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.startPressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$StartPressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return startPressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return startPressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (startPressed != null) {
      return startPressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return startPressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return startPressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (startPressed != null) {
      return startPressed(this);
    }
    return orElse();
  }
}

abstract class _StartPressed implements RecordingEvent {
  const factory _StartPressed() = _$StartPressedImpl;
}

/// @nodoc
abstract class _$$PausePressedImplCopyWith<$Res> {
  factory _$$PausePressedImplCopyWith(
    _$PausePressedImpl value,
    $Res Function(_$PausePressedImpl) then,
  ) = __$$PausePressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$PausePressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$PausePressedImpl>
    implements _$$PausePressedImplCopyWith<$Res> {
  __$$PausePressedImplCopyWithImpl(
    _$PausePressedImpl _value,
    $Res Function(_$PausePressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$PausePressedImpl with DiagnosticableTreeMixin implements _PausePressed {
  const _$PausePressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.pausePressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.pausePressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$PausePressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return pausePressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return pausePressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (pausePressed != null) {
      return pausePressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return pausePressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return pausePressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (pausePressed != null) {
      return pausePressed(this);
    }
    return orElse();
  }
}

abstract class _PausePressed implements RecordingEvent {
  const factory _PausePressed() = _$PausePressedImpl;
}

/// @nodoc
abstract class _$$ResumePressedImplCopyWith<$Res> {
  factory _$$ResumePressedImplCopyWith(
    _$ResumePressedImpl value,
    $Res Function(_$ResumePressedImpl) then,
  ) = __$$ResumePressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ResumePressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$ResumePressedImpl>
    implements _$$ResumePressedImplCopyWith<$Res> {
  __$$ResumePressedImplCopyWithImpl(
    _$ResumePressedImpl _value,
    $Res Function(_$ResumePressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ResumePressedImpl
    with DiagnosticableTreeMixin
    implements _ResumePressed {
  const _$ResumePressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.resumePressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingEvent.resumePressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ResumePressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return resumePressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return resumePressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (resumePressed != null) {
      return resumePressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return resumePressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return resumePressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (resumePressed != null) {
      return resumePressed(this);
    }
    return orElse();
  }
}

abstract class _ResumePressed implements RecordingEvent {
  const factory _ResumePressed() = _$ResumePressedImpl;
}

/// @nodoc
abstract class _$$StopPressedImplCopyWith<$Res> {
  factory _$$StopPressedImplCopyWith(
    _$StopPressedImpl value,
    $Res Function(_$StopPressedImpl) then,
  ) = __$$StopPressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$StopPressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$StopPressedImpl>
    implements _$$StopPressedImplCopyWith<$Res> {
  __$$StopPressedImplCopyWithImpl(
    _$StopPressedImpl _value,
    $Res Function(_$StopPressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$StopPressedImpl with DiagnosticableTreeMixin implements _StopPressed {
  const _$StopPressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.stopPressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.stopPressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$StopPressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return stopPressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return stopPressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (stopPressed != null) {
      return stopPressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return stopPressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return stopPressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (stopPressed != null) {
      return stopPressed(this);
    }
    return orElse();
  }
}

abstract class _StopPressed implements RecordingEvent {
  const factory _StopPressed() = _$StopPressedImpl;
}

/// @nodoc
abstract class _$$CancelPressedImplCopyWith<$Res> {
  factory _$$CancelPressedImplCopyWith(
    _$CancelPressedImpl value,
    $Res Function(_$CancelPressedImpl) then,
  ) = __$$CancelPressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CancelPressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$CancelPressedImpl>
    implements _$$CancelPressedImplCopyWith<$Res> {
  __$$CancelPressedImplCopyWithImpl(
    _$CancelPressedImpl _value,
    $Res Function(_$CancelPressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$CancelPressedImpl
    with DiagnosticableTreeMixin
    implements _CancelPressed {
  const _$CancelPressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.cancelPressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingEvent.cancelPressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$CancelPressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return cancelPressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return cancelPressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (cancelPressed != null) {
      return cancelPressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return cancelPressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return cancelPressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (cancelPressed != null) {
      return cancelPressed(this);
    }
    return orElse();
  }
}

abstract class _CancelPressed implements RecordingEvent {
  const factory _CancelPressed() = _$CancelPressedImpl;
}

/// @nodoc
abstract class _$$SavePressedImplCopyWith<$Res> {
  factory _$$SavePressedImplCopyWith(
    _$SavePressedImpl value,
    $Res Function(_$SavePressedImpl) then,
  ) = __$$SavePressedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SavePressedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$SavePressedImpl>
    implements _$$SavePressedImplCopyWith<$Res> {
  __$$SavePressedImplCopyWithImpl(
    _$SavePressedImpl _value,
    $Res Function(_$SavePressedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$SavePressedImpl with DiagnosticableTreeMixin implements _SavePressed {
  const _$SavePressedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.savePressed()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.savePressed'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$SavePressedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return savePressed();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return savePressed?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (savePressed != null) {
      return savePressed();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return savePressed(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return savePressed?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (savePressed != null) {
      return savePressed(this);
    }
    return orElse();
  }
}

abstract class _SavePressed implements RecordingEvent {
  const factory _SavePressed() = _$SavePressedImpl;
}

/// @nodoc
abstract class _$$TickImplCopyWith<$Res> {
  factory _$$TickImplCopyWith(
    _$TickImpl value,
    $Res Function(_$TickImpl) then,
  ) = __$$TickImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$TickImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$TickImpl>
    implements _$$TickImplCopyWith<$Res> {
  __$$TickImplCopyWithImpl(_$TickImpl _value, $Res Function(_$TickImpl) _then)
    : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$TickImpl with DiagnosticableTreeMixin implements _Tick {
  const _$TickImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.tick()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingEvent.tick'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$TickImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return tick();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return tick?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (tick != null) {
      return tick();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return tick(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return tick?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (tick != null) {
      return tick(this);
    }
    return orElse();
  }
}

abstract class _Tick implements RecordingEvent {
  const factory _Tick() = _$TickImpl;
}

/// @nodoc
abstract class _$$TemplateSelectedImplCopyWith<$Res> {
  factory _$$TemplateSelectedImplCopyWith(
    _$TemplateSelectedImpl value,
    $Res Function(_$TemplateSelectedImpl) then,
  ) = __$$TemplateSelectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String templateId});
}

/// @nodoc
class __$$TemplateSelectedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$TemplateSelectedImpl>
    implements _$$TemplateSelectedImplCopyWith<$Res> {
  __$$TemplateSelectedImplCopyWithImpl(
    _$TemplateSelectedImpl _value,
    $Res Function(_$TemplateSelectedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? templateId = null}) {
    return _then(
      _$TemplateSelectedImpl(
        null == templateId
            ? _value.templateId
            : templateId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$TemplateSelectedImpl
    with DiagnosticableTreeMixin
    implements _TemplateSelected {
  const _$TemplateSelectedImpl(this.templateId);

  @override
  final String templateId;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.templateSelected(templateId: $templateId)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingEvent.templateSelected'))
      ..add(DiagnosticsProperty('templateId', templateId));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemplateSelectedImpl &&
            (identical(other.templateId, templateId) ||
                other.templateId == templateId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, templateId);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemplateSelectedImplCopyWith<_$TemplateSelectedImpl> get copyWith =>
      __$$TemplateSelectedImplCopyWithImpl<_$TemplateSelectedImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return templateSelected(templateId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return templateSelected?.call(templateId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (templateSelected != null) {
      return templateSelected(templateId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return templateSelected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return templateSelected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (templateSelected != null) {
      return templateSelected(this);
    }
    return orElse();
  }
}

abstract class _TemplateSelected implements RecordingEvent {
  const factory _TemplateSelected(final String templateId) =
      _$TemplateSelectedImpl;

  String get templateId;

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemplateSelectedImplCopyWith<_$TemplateSelectedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NativeStateChangedImplCopyWith<$Res> {
  factory _$$NativeStateChangedImplCopyWith(
    _$NativeStateChangedImpl value,
    $Res Function(_$NativeStateChangedImpl) then,
  ) = __$$NativeStateChangedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({RecordState state});
}

/// @nodoc
class __$$NativeStateChangedImplCopyWithImpl<$Res>
    extends _$RecordingEventCopyWithImpl<$Res, _$NativeStateChangedImpl>
    implements _$$NativeStateChangedImplCopyWith<$Res> {
  __$$NativeStateChangedImplCopyWithImpl(
    _$NativeStateChangedImpl _value,
    $Res Function(_$NativeStateChangedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? state = null}) {
    return _then(
      _$NativeStateChangedImpl(
        null == state
            ? _value.state
            : state // ignore: cast_nullable_to_non_nullable
                  as RecordState,
      ),
    );
  }
}

/// @nodoc

class _$NativeStateChangedImpl
    with DiagnosticableTreeMixin
    implements _NativeStateChanged {
  const _$NativeStateChangedImpl(this.state);

  @override
  final RecordState state;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingEvent.nativeStateChanged(state: $state)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingEvent.nativeStateChanged'))
      ..add(DiagnosticsProperty('state', state));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NativeStateChangedImpl &&
            (identical(other.state, state) || other.state == state));
  }

  @override
  int get hashCode => Object.hash(runtimeType, state);

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NativeStateChangedImplCopyWith<_$NativeStateChangedImpl> get copyWith =>
      __$$NativeStateChangedImplCopyWithImpl<_$NativeStateChangedImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() opened,
    required TResult Function() startPressed,
    required TResult Function() pausePressed,
    required TResult Function() resumePressed,
    required TResult Function() stopPressed,
    required TResult Function() cancelPressed,
    required TResult Function() savePressed,
    required TResult Function() tick,
    required TResult Function(String templateId) templateSelected,
    required TResult Function(RecordState state) nativeStateChanged,
  }) {
    return nativeStateChanged(state);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? opened,
    TResult? Function()? startPressed,
    TResult? Function()? pausePressed,
    TResult? Function()? resumePressed,
    TResult? Function()? stopPressed,
    TResult? Function()? cancelPressed,
    TResult? Function()? savePressed,
    TResult? Function()? tick,
    TResult? Function(String templateId)? templateSelected,
    TResult? Function(RecordState state)? nativeStateChanged,
  }) {
    return nativeStateChanged?.call(state);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? opened,
    TResult Function()? startPressed,
    TResult Function()? pausePressed,
    TResult Function()? resumePressed,
    TResult Function()? stopPressed,
    TResult Function()? cancelPressed,
    TResult Function()? savePressed,
    TResult Function()? tick,
    TResult Function(String templateId)? templateSelected,
    TResult Function(RecordState state)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (nativeStateChanged != null) {
      return nativeStateChanged(state);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Opened value) opened,
    required TResult Function(_StartPressed value) startPressed,
    required TResult Function(_PausePressed value) pausePressed,
    required TResult Function(_ResumePressed value) resumePressed,
    required TResult Function(_StopPressed value) stopPressed,
    required TResult Function(_CancelPressed value) cancelPressed,
    required TResult Function(_SavePressed value) savePressed,
    required TResult Function(_Tick value) tick,
    required TResult Function(_TemplateSelected value) templateSelected,
    required TResult Function(_NativeStateChanged value) nativeStateChanged,
  }) {
    return nativeStateChanged(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Opened value)? opened,
    TResult? Function(_StartPressed value)? startPressed,
    TResult? Function(_PausePressed value)? pausePressed,
    TResult? Function(_ResumePressed value)? resumePressed,
    TResult? Function(_StopPressed value)? stopPressed,
    TResult? Function(_CancelPressed value)? cancelPressed,
    TResult? Function(_SavePressed value)? savePressed,
    TResult? Function(_Tick value)? tick,
    TResult? Function(_TemplateSelected value)? templateSelected,
    TResult? Function(_NativeStateChanged value)? nativeStateChanged,
  }) {
    return nativeStateChanged?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Opened value)? opened,
    TResult Function(_StartPressed value)? startPressed,
    TResult Function(_PausePressed value)? pausePressed,
    TResult Function(_ResumePressed value)? resumePressed,
    TResult Function(_StopPressed value)? stopPressed,
    TResult Function(_CancelPressed value)? cancelPressed,
    TResult Function(_SavePressed value)? savePressed,
    TResult Function(_Tick value)? tick,
    TResult Function(_TemplateSelected value)? templateSelected,
    TResult Function(_NativeStateChanged value)? nativeStateChanged,
    required TResult orElse(),
  }) {
    if (nativeStateChanged != null) {
      return nativeStateChanged(this);
    }
    return orElse();
  }
}

abstract class _NativeStateChanged implements RecordingEvent {
  const factory _NativeStateChanged(final RecordState state) =
      _$NativeStateChangedImpl;

  RecordState get state;

  /// Create a copy of RecordingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NativeStateChangedImplCopyWith<_$NativeStateChangedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RecordingState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecordingStateCopyWith<$Res> {
  factory $RecordingStateCopyWith(
    RecordingState value,
    $Res Function(RecordingState) then,
  ) = _$RecordingStateCopyWithImpl<$Res, RecordingState>;
}

/// @nodoc
class _$RecordingStateCopyWithImpl<$Res, $Val extends RecordingState>
    implements $RecordingStateCopyWith<$Res> {
  _$RecordingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$IdleImplCopyWith<$Res> {
  factory _$$IdleImplCopyWith(
    _$IdleImpl value,
    $Res Function(_$IdleImpl) then,
  ) = __$$IdleImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String templateId, int maxSeconds});
}

/// @nodoc
class __$$IdleImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$IdleImpl>
    implements _$$IdleImplCopyWith<$Res> {
  __$$IdleImplCopyWithImpl(_$IdleImpl _value, $Res Function(_$IdleImpl) _then)
    : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? templateId = null, Object? maxSeconds = null}) {
    return _then(
      _$IdleImpl(
        templateId: null == templateId
            ? _value.templateId
            : templateId // ignore: cast_nullable_to_non_nullable
                  as String,
        maxSeconds: null == maxSeconds
            ? _value.maxSeconds
            : maxSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$IdleImpl with DiagnosticableTreeMixin implements _Idle {
  const _$IdleImpl({
    this.templateId = RecordingTemplateIds.founderPitch,
    this.maxSeconds = kMaxRecordingDurationSeconds,
  });

  @override
  @JsonKey()
  final String templateId;

  /// Longest take allowed right now: min(recorder cap, quota left).
  @override
  @JsonKey()
  final int maxSeconds;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.idle(templateId: $templateId, maxSeconds: $maxSeconds)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingState.idle'))
      ..add(DiagnosticsProperty('templateId', templateId))
      ..add(DiagnosticsProperty('maxSeconds', maxSeconds));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IdleImpl &&
            (identical(other.templateId, templateId) ||
                other.templateId == templateId) &&
            (identical(other.maxSeconds, maxSeconds) ||
                other.maxSeconds == maxSeconds));
  }

  @override
  int get hashCode => Object.hash(runtimeType, templateId, maxSeconds);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IdleImplCopyWith<_$IdleImpl> get copyWith =>
      __$$IdleImplCopyWithImpl<_$IdleImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return idle(templateId, maxSeconds);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return idle?.call(templateId, maxSeconds);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle(templateId, maxSeconds);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return idle(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return idle?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (idle != null) {
      return idle(this);
    }
    return orElse();
  }
}

abstract class _Idle implements RecordingState {
  const factory _Idle({final String templateId, final int maxSeconds}) =
      _$IdleImpl;

  String get templateId;

  /// Longest take allowed right now: min(recorder cap, quota left).
  int get maxSeconds;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IdleImplCopyWith<_$IdleImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RecordingImplCopyWith<$Res> {
  factory _$$RecordingImplCopyWith(
    _$RecordingImpl value,
    $Res Function(_$RecordingImpl) then,
  ) = __$$RecordingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({
    int elapsedSeconds,
    String filePath,
    bool isPaused,
    bool interrupted,
  });
}

/// @nodoc
class __$$RecordingImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$RecordingImpl>
    implements _$$RecordingImplCopyWith<$Res> {
  __$$RecordingImplCopyWithImpl(
    _$RecordingImpl _value,
    $Res Function(_$RecordingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? elapsedSeconds = null,
    Object? filePath = null,
    Object? isPaused = null,
    Object? interrupted = null,
  }) {
    return _then(
      _$RecordingImpl(
        elapsedSeconds: null == elapsedSeconds
            ? _value.elapsedSeconds
            : elapsedSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        filePath: null == filePath
            ? _value.filePath
            : filePath // ignore: cast_nullable_to_non_nullable
                  as String,
        isPaused: null == isPaused
            ? _value.isPaused
            : isPaused // ignore: cast_nullable_to_non_nullable
                  as bool,
        interrupted: null == interrupted
            ? _value.interrupted
            : interrupted // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$RecordingImpl with DiagnosticableTreeMixin implements _Recording {
  const _$RecordingImpl({
    required this.elapsedSeconds,
    required this.filePath,
    this.isPaused = false,
    this.interrupted = false,
  });

  @override
  final int elapsedSeconds;
  @override
  final String filePath;
  @override
  @JsonKey()
  final bool isPaused;

  /// Paused by the system (phone call, another app), not by the user.
  /// The plugin resumes on its own when the interruption ends.
  @override
  @JsonKey()
  final bool interrupted;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.recording(elapsedSeconds: $elapsedSeconds, filePath: $filePath, isPaused: $isPaused, interrupted: $interrupted)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingState.recording'))
      ..add(DiagnosticsProperty('elapsedSeconds', elapsedSeconds))
      ..add(DiagnosticsProperty('filePath', filePath))
      ..add(DiagnosticsProperty('isPaused', isPaused))
      ..add(DiagnosticsProperty('interrupted', interrupted));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecordingImpl &&
            (identical(other.elapsedSeconds, elapsedSeconds) ||
                other.elapsedSeconds == elapsedSeconds) &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.isPaused, isPaused) ||
                other.isPaused == isPaused) &&
            (identical(other.interrupted, interrupted) ||
                other.interrupted == interrupted));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, elapsedSeconds, filePath, isPaused, interrupted);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecordingImplCopyWith<_$RecordingImpl> get copyWith =>
      __$$RecordingImplCopyWithImpl<_$RecordingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return recording(elapsedSeconds, filePath, isPaused, interrupted);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return recording?.call(elapsedSeconds, filePath, isPaused, interrupted);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (recording != null) {
      return recording(elapsedSeconds, filePath, isPaused, interrupted);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return recording(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return recording?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (recording != null) {
      return recording(this);
    }
    return orElse();
  }
}

abstract class _Recording implements RecordingState {
  const factory _Recording({
    required final int elapsedSeconds,
    required final String filePath,
    final bool isPaused,
    final bool interrupted,
  }) = _$RecordingImpl;

  int get elapsedSeconds;
  String get filePath;
  bool get isPaused;

  /// Paused by the system (phone call, another app), not by the user.
  /// The plugin resumes on its own when the interruption ends.
  bool get interrupted;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecordingImplCopyWith<_$RecordingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ReadyToSaveImplCopyWith<$Res> {
  factory _$$ReadyToSaveImplCopyWith(
    _$ReadyToSaveImpl value,
    $Res Function(_$ReadyToSaveImpl) then,
  ) = __$$ReadyToSaveImplCopyWithImpl<$Res>;
  @useResult
  $Res call({
    String filePath,
    int durationSeconds,
    bool uploadFailed,
    bool stoppedEarly,
  });
}

/// @nodoc
class __$$ReadyToSaveImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$ReadyToSaveImpl>
    implements _$$ReadyToSaveImplCopyWith<$Res> {
  __$$ReadyToSaveImplCopyWithImpl(
    _$ReadyToSaveImpl _value,
    $Res Function(_$ReadyToSaveImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filePath = null,
    Object? durationSeconds = null,
    Object? uploadFailed = null,
    Object? stoppedEarly = null,
  }) {
    return _then(
      _$ReadyToSaveImpl(
        filePath: null == filePath
            ? _value.filePath
            : filePath // ignore: cast_nullable_to_non_nullable
                  as String,
        durationSeconds: null == durationSeconds
            ? _value.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        uploadFailed: null == uploadFailed
            ? _value.uploadFailed
            : uploadFailed // ignore: cast_nullable_to_non_nullable
                  as bool,
        stoppedEarly: null == stoppedEarly
            ? _value.stoppedEarly
            : stoppedEarly // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$ReadyToSaveImpl with DiagnosticableTreeMixin implements _ReadyToSave {
  const _$ReadyToSaveImpl({
    required this.filePath,
    required this.durationSeconds,
    this.uploadFailed = false,
    this.stoppedEarly = false,
  });

  @override
  final String filePath;
  @override
  final int durationSeconds;

  /// The last upload failed but the take is still on disk: the page
  /// offers "retry upload" (savePressed) or "delete" (cancelPressed).
  @override
  @JsonKey()
  final bool uploadFailed;

  /// The recorder stopped on its own (failure) before the user tapped
  /// done; the file holds what was captured until then.
  @override
  @JsonKey()
  final bool stoppedEarly;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.readyToSave(filePath: $filePath, durationSeconds: $durationSeconds, uploadFailed: $uploadFailed, stoppedEarly: $stoppedEarly)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingState.readyToSave'))
      ..add(DiagnosticsProperty('filePath', filePath))
      ..add(DiagnosticsProperty('durationSeconds', durationSeconds))
      ..add(DiagnosticsProperty('uploadFailed', uploadFailed))
      ..add(DiagnosticsProperty('stoppedEarly', stoppedEarly));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReadyToSaveImpl &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.uploadFailed, uploadFailed) ||
                other.uploadFailed == uploadFailed) &&
            (identical(other.stoppedEarly, stoppedEarly) ||
                other.stoppedEarly == stoppedEarly));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    filePath,
    durationSeconds,
    uploadFailed,
    stoppedEarly,
  );

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReadyToSaveImplCopyWith<_$ReadyToSaveImpl> get copyWith =>
      __$$ReadyToSaveImplCopyWithImpl<_$ReadyToSaveImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return readyToSave(filePath, durationSeconds, uploadFailed, stoppedEarly);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return readyToSave?.call(
      filePath,
      durationSeconds,
      uploadFailed,
      stoppedEarly,
    );
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (readyToSave != null) {
      return readyToSave(filePath, durationSeconds, uploadFailed, stoppedEarly);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return readyToSave(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return readyToSave?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (readyToSave != null) {
      return readyToSave(this);
    }
    return orElse();
  }
}

abstract class _ReadyToSave implements RecordingState {
  const factory _ReadyToSave({
    required final String filePath,
    required final int durationSeconds,
    final bool uploadFailed,
    final bool stoppedEarly,
  }) = _$ReadyToSaveImpl;

  String get filePath;
  int get durationSeconds;

  /// The last upload failed but the take is still on disk: the page
  /// offers "retry upload" (savePressed) or "delete" (cancelPressed).
  bool get uploadFailed;

  /// The recorder stopped on its own (failure) before the user tapped
  /// done; the file holds what was captured until then.
  bool get stoppedEarly;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReadyToSaveImplCopyWith<_$ReadyToSaveImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UploadingImplCopyWith<$Res> {
  factory _$$UploadingImplCopyWith(
    _$UploadingImpl value,
    $Res Function(_$UploadingImpl) then,
  ) = __$$UploadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$UploadingImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$UploadingImpl>
    implements _$$UploadingImplCopyWith<$Res> {
  __$$UploadingImplCopyWithImpl(
    _$UploadingImpl _value,
    $Res Function(_$UploadingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$UploadingImpl with DiagnosticableTreeMixin implements _Uploading {
  const _$UploadingImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.uploading()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingState.uploading'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$UploadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return uploading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return uploading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (uploading != null) {
      return uploading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return uploading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return uploading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (uploading != null) {
      return uploading(this);
    }
    return orElse();
  }
}

abstract class _Uploading implements RecordingState {
  const factory _Uploading() = _$UploadingImpl;
}

/// @nodoc
abstract class _$$SuccessImplCopyWith<$Res> {
  factory _$$SuccessImplCopyWith(
    _$SuccessImpl value,
    $Res Function(_$SuccessImpl) then,
  ) = __$$SuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AudioNote note});
}

/// @nodoc
class __$$SuccessImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$SuccessImpl>
    implements _$$SuccessImplCopyWith<$Res> {
  __$$SuccessImplCopyWithImpl(
    _$SuccessImpl _value,
    $Res Function(_$SuccessImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? note = null}) {
    return _then(
      _$SuccessImpl(
        null == note
            ? _value.note
            : note // ignore: cast_nullable_to_non_nullable
                  as AudioNote,
      ),
    );
  }
}

/// @nodoc

class _$SuccessImpl with DiagnosticableTreeMixin implements _Success {
  const _$SuccessImpl(this.note);

  @override
  final AudioNote note;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.success(note: $note)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingState.success'))
      ..add(DiagnosticsProperty('note', note));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuccessImpl &&
            (identical(other.note, note) || other.note == note));
  }

  @override
  int get hashCode => Object.hash(runtimeType, note);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuccessImplCopyWith<_$SuccessImpl> get copyWith =>
      __$$SuccessImplCopyWithImpl<_$SuccessImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return success(note);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return success?.call(note);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(note);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class _Success implements RecordingState {
  const factory _Success(final AudioNote note) = _$SuccessImpl;

  AudioNote get note;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuccessImplCopyWith<_$SuccessImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$FailureImplCopyWith<$Res> {
  factory _$$FailureImplCopyWith(
    _$FailureImpl value,
    $Res Function(_$FailureImpl) then,
  ) = __$$FailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({RecordingError error});
}

/// @nodoc
class __$$FailureImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$FailureImpl>
    implements _$$FailureImplCopyWith<$Res> {
  __$$FailureImplCopyWithImpl(
    _$FailureImpl _value,
    $Res Function(_$FailureImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? error = null}) {
    return _then(
      _$FailureImpl(
        null == error
            ? _value.error
            : error // ignore: cast_nullable_to_non_nullable
                  as RecordingError,
      ),
    );
  }
}

/// @nodoc

class _$FailureImpl with DiagnosticableTreeMixin implements _Failure {
  const _$FailureImpl(this.error);

  @override
  final RecordingError error;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.failure(error: $error)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'RecordingState.failure'))
      ..add(DiagnosticsProperty('error', error));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FailureImpl &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, error);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FailureImplCopyWith<_$FailureImpl> get copyWith =>
      __$$FailureImplCopyWithImpl<_$FailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return failure(error);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return failure?.call(error);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(error);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class _Failure implements RecordingState {
  const factory _Failure(final RecordingError error) = _$FailureImpl;

  RecordingError get error;

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FailureImplCopyWith<_$FailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LimitReachedImplCopyWith<$Res> {
  factory _$$LimitReachedImplCopyWith(
    _$LimitReachedImpl value,
    $Res Function(_$LimitReachedImpl) then,
  ) = __$$LimitReachedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LimitReachedImplCopyWithImpl<$Res>
    extends _$RecordingStateCopyWithImpl<$Res, _$LimitReachedImpl>
    implements _$$LimitReachedImplCopyWith<$Res> {
  __$$LimitReachedImplCopyWithImpl(
    _$LimitReachedImpl _value,
    $Res Function(_$LimitReachedImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecordingState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$LimitReachedImpl with DiagnosticableTreeMixin implements _LimitReached {
  const _$LimitReachedImpl();

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'RecordingState.limitReached()';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty('type', 'RecordingState.limitReached'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LimitReachedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String templateId, int maxSeconds) idle,
    required TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )
    recording,
    required TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )
    readyToSave,
    required TResult Function() uploading,
    required TResult Function(AudioNote note) success,
    required TResult Function(RecordingError error) failure,
    required TResult Function() limitReached,
  }) {
    return limitReached();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String templateId, int maxSeconds)? idle,
    TResult? Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult? Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult? Function()? uploading,
    TResult? Function(AudioNote note)? success,
    TResult? Function(RecordingError error)? failure,
    TResult? Function()? limitReached,
  }) {
    return limitReached?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String templateId, int maxSeconds)? idle,
    TResult Function(
      int elapsedSeconds,
      String filePath,
      bool isPaused,
      bool interrupted,
    )?
    recording,
    TResult Function(
      String filePath,
      int durationSeconds,
      bool uploadFailed,
      bool stoppedEarly,
    )?
    readyToSave,
    TResult Function()? uploading,
    TResult Function(AudioNote note)? success,
    TResult Function(RecordingError error)? failure,
    TResult Function()? limitReached,
    required TResult orElse(),
  }) {
    if (limitReached != null) {
      return limitReached();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Idle value) idle,
    required TResult Function(_Recording value) recording,
    required TResult Function(_ReadyToSave value) readyToSave,
    required TResult Function(_Uploading value) uploading,
    required TResult Function(_Success value) success,
    required TResult Function(_Failure value) failure,
    required TResult Function(_LimitReached value) limitReached,
  }) {
    return limitReached(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Idle value)? idle,
    TResult? Function(_Recording value)? recording,
    TResult? Function(_ReadyToSave value)? readyToSave,
    TResult? Function(_Uploading value)? uploading,
    TResult? Function(_Success value)? success,
    TResult? Function(_Failure value)? failure,
    TResult? Function(_LimitReached value)? limitReached,
  }) {
    return limitReached?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Idle value)? idle,
    TResult Function(_Recording value)? recording,
    TResult Function(_ReadyToSave value)? readyToSave,
    TResult Function(_Uploading value)? uploading,
    TResult Function(_Success value)? success,
    TResult Function(_Failure value)? failure,
    TResult Function(_LimitReached value)? limitReached,
    required TResult orElse(),
  }) {
    if (limitReached != null) {
      return limitReached(this);
    }
    return orElse();
  }
}

abstract class _LimitReached implements RecordingState {
  const factory _LimitReached() = _$LimitReachedImpl;
}
