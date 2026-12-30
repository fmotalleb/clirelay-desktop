// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'keys_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Selection {

 String? get id; String? get model; List<String> get models; bool get loading; Failure? get error;
/// Create a copy of Selection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectionCopyWith<Selection> get copyWith => _$SelectionCopyWithImpl<Selection>(this as Selection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Selection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Selection&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.model, _this.model) || other.model == _this.model)&&const DeepCollectionEquality().equals(other.models, _this.models)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as Selection;
  return Object.hash(runtimeType,_this.id,_this.model,const DeepCollectionEquality().hash(_this.models),_this.loading,_this.error);
}

@override
String toString() {
  final _this = this as Selection;
  return 'Selection(id: ${_this.id}, model: ${_this.model}, models: ${_this.models}, loading: ${_this.loading}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $SelectionCopyWith<$Res>  {
  factory $SelectionCopyWith(Selection value, $Res Function(Selection) _then) = _$SelectionCopyWithImpl;
@useResult
$Res call({
 String? id, String? model, List<String> models, bool loading, Failure? error
});




}
/// @nodoc
class _$SelectionCopyWithImpl<$Res>
    implements $SelectionCopyWith<$Res> {
  _$SelectionCopyWithImpl(this._self, this._then);

  final Selection _self;
  final $Res Function(Selection) _then;

/// Create a copy of Selection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? model = freezed,Object? models = null,Object? loading = null,Object? error = freezed,}) {
  return _then(Selection(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<String>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [Selection].
extension SelectionPatterns on Selection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Selection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Selection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Selection value)  $default,){
final _that = this;
switch (_that) {
case _Selection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Selection value)?  $default,){
final _that = this;
switch (_that) {
case _Selection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? model,  List<String> models,  bool loading,  Failure? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Selection() when $default != null:
return $default(_that.id,_that.model,_that.models,_that.loading,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? model,  List<String> models,  bool loading,  Failure? error)  $default,) {final _that = this;
switch (_that) {
case _Selection():
return $default(_that.id,_that.model,_that.models,_that.loading,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? model,  List<String> models,  bool loading,  Failure? error)?  $default,) {final _that = this;
switch (_that) {
case _Selection() when $default != null:
return $default(_that.id,_that.model,_that.models,_that.loading,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _Selection implements Selection {
  const _Selection({this.id, this.model,  List<String> models = const [], this.loading = false, this.error}): _models = models;
  

@override final  String? id;
@override final  String? model;
 final  List<String> _models;
@override@JsonKey() List<String> get models {
  if (_models is EqualUnmodifiableListView) return _models;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_models);
}

@override@JsonKey() final  bool loading;
@override final  Failure? error;

/// Create a copy of Selection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SelectionCopyWith<_Selection> get copyWith => __$SelectionCopyWithImpl<_Selection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Selection&&(identical(other.id, id) || other.id == id)&&(identical(other.model, model) || other.model == model)&&const DeepCollectionEquality().equals(other.models, _models)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,model,const DeepCollectionEquality().hash(_models),loading,error);
}

@override
String toString() {
    return 'Selection(id: $id, model: $model, models: $models, loading: $loading, error: $error)';
}


}

/// @nodoc
abstract mixin class _$SelectionCopyWith<$Res> implements $SelectionCopyWith<$Res> {
  factory _$SelectionCopyWith(_Selection value, $Res Function(_Selection) _then) = __$SelectionCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? model, List<String> models, bool loading, Failure? error
});




}
/// @nodoc
class __$SelectionCopyWithImpl<$Res>
    implements _$SelectionCopyWith<$Res> {
  __$SelectionCopyWithImpl(this._self, this._then);

  final _Selection _self;
  final $Res Function(_Selection) _then;

/// Create a copy of Selection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? model = freezed,Object? models = null,Object? loading = null,Object? error = freezed,}) {
  return _then(_Selection(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,models: null == models ? _self._models : models // ignore: cast_nullable_to_non_nullable
as List<String>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

/// @nodoc
mixin _$KeyAction {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyAction);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'KeyAction()';
}


}

/// @nodoc
class $KeyActionCopyWith<$Res>  {
$KeyActionCopyWith(KeyAction _, $Res Function(KeyAction) __);
}


/// Adds pattern-matching-related methods to [KeyAction].
extension KeyActionPatterns on KeyAction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Select value)?  select,TResult Function( Discover value)?  discover,TResult Function( Choose value)?  choose,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Select() when select != null:
return select(_that);case Discover() when discover != null:
return discover(_that);case Choose() when choose != null:
return choose(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Select value)  select,required TResult Function( Discover value)  discover,required TResult Function( Choose value)  choose,}){
final _that = this;
switch (_that) {
case Select():
return select(_that);case Discover():
return discover(_that);case Choose():
return choose(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Select value)?  select,TResult? Function( Discover value)?  discover,TResult? Function( Choose value)?  choose,}){
final _that = this;
switch (_that) {
case Select() when select != null:
return select(_that);case Discover() when discover != null:
return discover(_that);case Choose() when choose != null:
return choose(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Snapshot snapshot,  String? id)?  select,TResult Function()?  discover,TResult Function( String model)?  choose,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Select() when select != null:
return select(_that.snapshot,_that.id);case Discover() when discover != null:
return discover();case Choose() when choose != null:
return choose(_that.model);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Snapshot snapshot,  String? id)  select,required TResult Function()  discover,required TResult Function( String model)  choose,}) {final _that = this;
switch (_that) {
case Select():
return select(_that.snapshot,_that.id);case Discover():
return discover();case Choose():
return choose(_that.model);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Snapshot snapshot,  String? id)?  select,TResult? Function()?  discover,TResult? Function( String model)?  choose,}) {final _that = this;
switch (_that) {
case Select() when select != null:
return select(_that.snapshot,_that.id);case Discover() when discover != null:
return discover();case Choose() when choose != null:
return choose(_that.model);case _:
  return null;

}
}

}

/// @nodoc


class Select implements KeyAction {
  const Select(this.snapshot, this.id);
  

 final  Snapshot snapshot;
 final  String? id;

/// Create a copy of KeyAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectCopyWith<Select> get copyWith => _$SelectCopyWithImpl<Select>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Select&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot,id);
}

@override
String toString() {
    return 'KeyAction.select(snapshot: $snapshot, id: $id)';
}


}

/// @nodoc
abstract mixin class $SelectCopyWith<$Res> implements $KeyActionCopyWith<$Res> {
  factory $SelectCopyWith(Select value, $Res Function(Select) _then) = _$SelectCopyWithImpl;
@useResult
$Res call({
 Snapshot snapshot, String? id
});


$SnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$SelectCopyWithImpl<$Res>
    implements $SelectCopyWith<$Res> {
  _$SelectCopyWithImpl(this._self, this._then);

  final Select _self;
  final $Res Function(Select) _then;

/// Create a copy of KeyAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? snapshot = null,Object? id = freezed,}) {
  return _then(Select(
null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Snapshot,freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of KeyAction
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SnapshotCopyWith<$Res> get snapshot {
  
  return $SnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

/// @nodoc


class Discover implements KeyAction {
  const Discover();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Discover);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'KeyAction.discover()';
}


}




/// @nodoc


class Choose implements KeyAction {
  const Choose(this.model);
  

 final  String model;

/// Create a copy of KeyAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChooseCopyWith<Choose> get copyWith => _$ChooseCopyWithImpl<Choose>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Choose&&(identical(other.model, model) || other.model == model));
}


@override
int get hashCode {
    return Object.hash(runtimeType,model);
}

@override
String toString() {
    return 'KeyAction.choose(model: $model)';
}


}

/// @nodoc
abstract mixin class $ChooseCopyWith<$Res> implements $KeyActionCopyWith<$Res> {
  factory $ChooseCopyWith(Choose value, $Res Function(Choose) _then) = _$ChooseCopyWithImpl;
@useResult
$Res call({
 String model
});




}
/// @nodoc
class _$ChooseCopyWithImpl<$Res>
    implements $ChooseCopyWith<$Res> {
  _$ChooseCopyWithImpl(this._self, this._then);

  final Choose _self;
  final $Res Function(Choose) _then;

/// Create a copy of KeyAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? model = null,}) {
  return _then(Choose(
null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
