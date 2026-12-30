// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quota_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuotaState {

 Snapshot? get snapshot; bool get stale; bool get busy; Failure? get error; DateTime? get next;
/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuotaStateCopyWith<QuotaState> get copyWith => _$QuotaStateCopyWithImpl<QuotaState>(this as QuotaState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuotaState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuotaState&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.stale, _this.stale) || other.stale == _this.stale)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.next, _this.next) || other.next == _this.next));
}


@override
int get hashCode {
  final _this = this as QuotaState;
  return Object.hash(runtimeType,_this.snapshot,_this.stale,_this.busy,_this.error,_this.next);
}

@override
String toString() {
  final _this = this as QuotaState;
  return 'QuotaState(snapshot: ${_this.snapshot}, stale: ${_this.stale}, busy: ${_this.busy}, error: ${_this.error}, next: ${_this.next})';
}


}

/// @nodoc
abstract mixin class $QuotaStateCopyWith<$Res>  {
  factory $QuotaStateCopyWith(QuotaState value, $Res Function(QuotaState) _then) = _$QuotaStateCopyWithImpl;
@useResult
$Res call({
 Snapshot? snapshot, bool stale, bool busy, Failure? error, DateTime? next
});


$SnapshotCopyWith<$Res>? get snapshot;

}
/// @nodoc
class _$QuotaStateCopyWithImpl<$Res>
    implements $QuotaStateCopyWith<$Res> {
  _$QuotaStateCopyWithImpl(this._self, this._then);

  final QuotaState _self;
  final $Res Function(QuotaState) _then;

/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? snapshot = freezed,Object? stale = null,Object? busy = null,Object? error = freezed,Object? next = freezed,}) {
  return _then(QuotaState(
snapshot: freezed == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Snapshot?,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SnapshotCopyWith<$Res>? get snapshot {
    if (_self.snapshot == null) {
    return null;
  }

  return $SnapshotCopyWith<$Res>(_self.snapshot!, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuotaState].
extension QuotaStatePatterns on QuotaState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuotaState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuotaState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuotaState value)  $default,){
final _that = this;
switch (_that) {
case _QuotaState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuotaState value)?  $default,){
final _that = this;
switch (_that) {
case _QuotaState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Snapshot? snapshot,  bool stale,  bool busy,  Failure? error,  DateTime? next)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuotaState() when $default != null:
return $default(_that.snapshot,_that.stale,_that.busy,_that.error,_that.next);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Snapshot? snapshot,  bool stale,  bool busy,  Failure? error,  DateTime? next)  $default,) {final _that = this;
switch (_that) {
case _QuotaState():
return $default(_that.snapshot,_that.stale,_that.busy,_that.error,_that.next);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Snapshot? snapshot,  bool stale,  bool busy,  Failure? error,  DateTime? next)?  $default,) {final _that = this;
switch (_that) {
case _QuotaState() when $default != null:
return $default(_that.snapshot,_that.stale,_that.busy,_that.error,_that.next);case _:
  return null;

}
}

}

/// @nodoc


class _QuotaState extends QuotaState {
  const _QuotaState({this.snapshot, this.stale = false, this.busy = false, this.error, this.next}): super._();
  

@override final  Snapshot? snapshot;
@override@JsonKey() final  bool stale;
@override@JsonKey() final  bool busy;
@override final  Failure? error;
@override final  DateTime? next;

/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuotaStateCopyWith<_QuotaState> get copyWith => __$QuotaStateCopyWithImpl<_QuotaState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuotaState&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.stale, stale) || other.stale == stale)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.error, error) || other.error == error)&&(identical(other.next, next) || other.next == next));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot,stale,busy,error,next);
}

@override
String toString() {
    return 'QuotaState(snapshot: $snapshot, stale: $stale, busy: $busy, error: $error, next: $next)';
}


}

/// @nodoc
abstract mixin class _$QuotaStateCopyWith<$Res> implements $QuotaStateCopyWith<$Res> {
  factory _$QuotaStateCopyWith(_QuotaState value, $Res Function(_QuotaState) _then) = __$QuotaStateCopyWithImpl;
@override @useResult
$Res call({
 Snapshot? snapshot, bool stale, bool busy, Failure? error, DateTime? next
});


@override $SnapshotCopyWith<$Res>? get snapshot;

}
/// @nodoc
class __$QuotaStateCopyWithImpl<$Res>
    implements _$QuotaStateCopyWith<$Res> {
  __$QuotaStateCopyWithImpl(this._self, this._then);

  final _QuotaState _self;
  final $Res Function(_QuotaState) _then;

/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? snapshot = freezed,Object? stale = null,Object? busy = null,Object? error = freezed,Object? next = freezed,}) {
  return _then(_QuotaState(
snapshot: freezed == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Snapshot?,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of QuotaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SnapshotCopyWith<$Res>? get snapshot {
    if (_self.snapshot == null) {
    return null;
  }

  return $SnapshotCopyWith<$Res>(_self.snapshot!, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

// dart format on
