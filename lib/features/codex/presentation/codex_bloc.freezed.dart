// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'codex_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CodexAction {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CodexAction);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CodexAction()';
}


}

/// @nodoc
class $CodexActionCopyWith<$Res>  {
$CodexActionCopyWith(CodexAction _, $Res Function(CodexAction) __);
}


/// Adds pattern-matching-related methods to [CodexAction].
extension CodexActionPatterns on CodexAction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Inspect value)?  inspect,TResult Function( Prepare value)?  preview,TResult Function( Apply value)?  confirm,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Inspect() when inspect != null:
return inspect(_that);case Prepare() when preview != null:
return preview(_that);case Apply() when confirm != null:
return confirm(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Inspect value)  inspect,required TResult Function( Prepare value)  preview,required TResult Function( Apply value)  confirm,}){
final _that = this;
switch (_that) {
case Inspect():
return inspect(_that);case Prepare():
return preview(_that);case Apply():
return confirm(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Inspect value)?  inspect,TResult? Function( Prepare value)?  preview,TResult? Function( Apply value)?  confirm,}){
final _that = this;
switch (_that) {
case Inspect() when inspect != null:
return inspect(_that);case Prepare() when preview != null:
return preview(_that);case Apply() when confirm != null:
return confirm(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  inspect,TResult Function( CodexChange change)?  preview,TResult Function( Preview preview)?  confirm,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Inspect() when inspect != null:
return inspect();case Prepare() when preview != null:
return preview(_that.change);case Apply() when confirm != null:
return confirm(_that.preview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  inspect,required TResult Function( CodexChange change)  preview,required TResult Function( Preview preview)  confirm,}) {final _that = this;
switch (_that) {
case Inspect():
return inspect();case Prepare():
return preview(_that.change);case Apply():
return confirm(_that.preview);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  inspect,TResult? Function( CodexChange change)?  preview,TResult? Function( Preview preview)?  confirm,}) {final _that = this;
switch (_that) {
case Inspect() when inspect != null:
return inspect();case Prepare() when preview != null:
return preview(_that.change);case Apply() when confirm != null:
return confirm(_that.preview);case _:
  return null;

}
}

}

/// @nodoc


class Inspect implements CodexAction {
  const Inspect();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Inspect);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CodexAction.inspect()';
}


}




/// @nodoc


class Prepare implements CodexAction {
  const Prepare(this.change);
  

 final  CodexChange change;

/// Create a copy of CodexAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrepareCopyWith<Prepare> get copyWith => _$PrepareCopyWithImpl<Prepare>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Prepare&&(identical(other.change, change) || other.change == change));
}


@override
int get hashCode {
    return Object.hash(runtimeType,change);
}

@override
String toString() {
    return 'CodexAction.preview(change: $change)';
}


}

/// @nodoc
abstract mixin class $PrepareCopyWith<$Res> implements $CodexActionCopyWith<$Res> {
  factory $PrepareCopyWith(Prepare value, $Res Function(Prepare) _then) = _$PrepareCopyWithImpl;
@useResult
$Res call({
 CodexChange change
});




}
/// @nodoc
class _$PrepareCopyWithImpl<$Res>
    implements $PrepareCopyWith<$Res> {
  _$PrepareCopyWithImpl(this._self, this._then);

  final Prepare _self;
  final $Res Function(Prepare) _then;

/// Create a copy of CodexAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? change = null,}) {
  return _then(Prepare(
null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as CodexChange,
  ));
}


}

/// @nodoc


class Apply implements CodexAction {
  const Apply(this.preview);
  

 final  Preview preview;

/// Create a copy of CodexAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplyCopyWith<Apply> get copyWith => _$ApplyCopyWithImpl<Apply>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Apply&&(identical(other.preview, preview) || other.preview == preview));
}


@override
int get hashCode {
    return Object.hash(runtimeType,preview);
}

@override
String toString() {
    return 'CodexAction.confirm(preview: $preview)';
}


}

/// @nodoc
abstract mixin class $ApplyCopyWith<$Res> implements $CodexActionCopyWith<$Res> {
  factory $ApplyCopyWith(Apply value, $Res Function(Apply) _then) = _$ApplyCopyWithImpl;
@useResult
$Res call({
 Preview preview
});




}
/// @nodoc
class _$ApplyCopyWithImpl<$Res>
    implements $ApplyCopyWith<$Res> {
  _$ApplyCopyWithImpl(this._self, this._then);

  final Apply _self;
  final $Res Function(Apply) _then;

/// Create a copy of CodexAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,}) {
  return _then(Apply(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as Preview,
  ));
}


}

/// @nodoc
mixin _$CodexState {

 CodexStatus? get status; bool get busy; Preview? get preview; Failure? get error; String? get result;
/// Create a copy of CodexState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodexStateCopyWith<CodexState> get copyWith => _$CodexStateCopyWithImpl<CodexState>(this as CodexState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CodexState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodexState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.result, _this.result) || other.result == _this.result));
}


@override
int get hashCode {
  final _this = this as CodexState;
  return Object.hash(runtimeType,_this.status,_this.busy,_this.preview,_this.error,_this.result);
}

@override
String toString() {
  final _this = this as CodexState;
  return 'CodexState(status: ${_this.status}, busy: ${_this.busy}, preview: ${_this.preview}, error: ${_this.error}, result: ${_this.result})';
}


}

/// @nodoc
abstract mixin class $CodexStateCopyWith<$Res>  {
  factory $CodexStateCopyWith(CodexState value, $Res Function(CodexState) _then) = _$CodexStateCopyWithImpl;
@useResult
$Res call({
 CodexStatus? status, bool busy, Preview? preview, Failure? error, String? result
});




}
/// @nodoc
class _$CodexStateCopyWithImpl<$Res>
    implements $CodexStateCopyWith<$Res> {
  _$CodexStateCopyWithImpl(this._self, this._then);

  final CodexState _self;
  final $Res Function(CodexState) _then;

/// Create a copy of CodexState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? busy = null,Object? preview = freezed,Object? error = freezed,Object? result = freezed,}) {
  return _then(CodexState(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CodexStatus?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as Preview?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CodexState].
extension CodexStatePatterns on CodexState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodexState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodexState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodexState value)  $default,){
final _that = this;
switch (_that) {
case _CodexState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodexState value)?  $default,){
final _that = this;
switch (_that) {
case _CodexState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CodexStatus? status,  bool busy,  Preview? preview,  Failure? error,  String? result)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodexState() when $default != null:
return $default(_that.status,_that.busy,_that.preview,_that.error,_that.result);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CodexStatus? status,  bool busy,  Preview? preview,  Failure? error,  String? result)  $default,) {final _that = this;
switch (_that) {
case _CodexState():
return $default(_that.status,_that.busy,_that.preview,_that.error,_that.result);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CodexStatus? status,  bool busy,  Preview? preview,  Failure? error,  String? result)?  $default,) {final _that = this;
switch (_that) {
case _CodexState() when $default != null:
return $default(_that.status,_that.busy,_that.preview,_that.error,_that.result);case _:
  return null;

}
}

}

/// @nodoc


class _CodexState implements CodexState {
  const _CodexState({this.status, this.busy = false, this.preview, this.error, this.result});
  

@override final  CodexStatus? status;
@override@JsonKey() final  bool busy;
@override final  Preview? preview;
@override final  Failure? error;
@override final  String? result;

/// Create a copy of CodexState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodexStateCopyWith<_CodexState> get copyWith => __$CodexStateCopyWithImpl<_CodexState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodexState&&(identical(other.status, status) || other.status == status)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.error, error) || other.error == error)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,busy,preview,error,result);
}

@override
String toString() {
    return 'CodexState(status: $status, busy: $busy, preview: $preview, error: $error, result: $result)';
}


}

/// @nodoc
abstract mixin class _$CodexStateCopyWith<$Res> implements $CodexStateCopyWith<$Res> {
  factory _$CodexStateCopyWith(_CodexState value, $Res Function(_CodexState) _then) = __$CodexStateCopyWithImpl;
@override @useResult
$Res call({
 CodexStatus? status, bool busy, Preview? preview, Failure? error, String? result
});




}
/// @nodoc
class __$CodexStateCopyWithImpl<$Res>
    implements _$CodexStateCopyWith<$Res> {
  __$CodexStateCopyWithImpl(this._self, this._then);

  final _CodexState _self;
  final $Res Function(_CodexState) _then;

/// Create a copy of CodexState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? busy = null,Object? preview = freezed,Object? error = freezed,Object? result = freezed,}) {
  return _then(_CodexState(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CodexStatus?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as Preview?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
