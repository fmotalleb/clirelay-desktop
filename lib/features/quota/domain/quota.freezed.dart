// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quota.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuotaBucket {

 String? get keyId; String? get ruleId; String get metric; String get window; double get limit; double get used; DateTime? get resetsAt;
/// Create a copy of QuotaBucket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuotaBucketCopyWith<QuotaBucket> get copyWith => _$QuotaBucketCopyWithImpl<QuotaBucket>(this as QuotaBucket, _$identity);

  /// Serializes this QuotaBucket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuotaBucket;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuotaBucket&&(identical(other.keyId, _this.keyId) || other.keyId == _this.keyId)&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.metric, _this.metric) || other.metric == _this.metric)&&(identical(other.window, _this.window) || other.window == _this.window)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.used, _this.used) || other.used == _this.used)&&(identical(other.resetsAt, _this.resetsAt) || other.resetsAt == _this.resetsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuotaBucket;
  return Object.hash(runtimeType,_this.keyId,_this.ruleId,_this.metric,_this.window,_this.limit,_this.used,_this.resetsAt);
}

@override
String toString() {
  final _this = this as QuotaBucket;
  return 'QuotaBucket(keyId: ${_this.keyId}, ruleId: ${_this.ruleId}, metric: ${_this.metric}, window: ${_this.window}, limit: ${_this.limit}, used: ${_this.used}, resetsAt: ${_this.resetsAt})';
}


}

/// @nodoc
abstract mixin class $QuotaBucketCopyWith<$Res>  {
  factory $QuotaBucketCopyWith(QuotaBucket value, $Res Function(QuotaBucket) _then) = _$QuotaBucketCopyWithImpl;
@useResult
$Res call({
 String? keyId, String? ruleId, String metric, String window, double limit, double used, DateTime? resetsAt
});




}
/// @nodoc
class _$QuotaBucketCopyWithImpl<$Res>
    implements $QuotaBucketCopyWith<$Res> {
  _$QuotaBucketCopyWithImpl(this._self, this._then);

  final QuotaBucket _self;
  final $Res Function(QuotaBucket) _then;

/// Create a copy of QuotaBucket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? keyId = freezed,Object? ruleId = freezed,Object? metric = null,Object? window = null,Object? limit = null,Object? used = null,Object? resetsAt = freezed,}) {
  return _then(QuotaBucket(
keyId: freezed == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String?,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as String,window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as String,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as double,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuotaBucket].
extension QuotaBucketPatterns on QuotaBucket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuotaBucket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuotaBucket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuotaBucket value)  $default,){
final _that = this;
switch (_that) {
case _QuotaBucket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuotaBucket value)?  $default,){
final _that = this;
switch (_that) {
case _QuotaBucket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? keyId,  String? ruleId,  String metric,  String window,  double limit,  double used,  DateTime? resetsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuotaBucket() when $default != null:
return $default(_that.keyId,_that.ruleId,_that.metric,_that.window,_that.limit,_that.used,_that.resetsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? keyId,  String? ruleId,  String metric,  String window,  double limit,  double used,  DateTime? resetsAt)  $default,) {final _that = this;
switch (_that) {
case _QuotaBucket():
return $default(_that.keyId,_that.ruleId,_that.metric,_that.window,_that.limit,_that.used,_that.resetsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? keyId,  String? ruleId,  String metric,  String window,  double limit,  double used,  DateTime? resetsAt)?  $default,) {final _that = this;
switch (_that) {
case _QuotaBucket() when $default != null:
return $default(_that.keyId,_that.ruleId,_that.metric,_that.window,_that.limit,_that.used,_that.resetsAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuotaBucket extends QuotaBucket {
  const _QuotaBucket({this.keyId, this.ruleId, required this.metric, required this.window, required this.limit, required this.used, this.resetsAt}): super._();
  factory _QuotaBucket.fromJson(Map<String, dynamic> json) => _$QuotaBucketFromJson(json);

@override final  String? keyId;
@override final  String? ruleId;
@override final  String metric;
@override final  String window;
@override final  double limit;
@override final  double used;
@override final  DateTime? resetsAt;

/// Create a copy of QuotaBucket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuotaBucketCopyWith<_QuotaBucket> get copyWith => __$QuotaBucketCopyWithImpl<_QuotaBucket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuotaBucketToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuotaBucket&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.metric, metric) || other.metric == metric)&&(identical(other.window, window) || other.window == window)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.resetsAt, resetsAt) || other.resetsAt == resetsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,keyId,ruleId,metric,window,limit,used,resetsAt);
}

@override
String toString() {
    return 'QuotaBucket(keyId: $keyId, ruleId: $ruleId, metric: $metric, window: $window, limit: $limit, used: $used, resetsAt: $resetsAt)';
}


}

/// @nodoc
abstract mixin class _$QuotaBucketCopyWith<$Res> implements $QuotaBucketCopyWith<$Res> {
  factory _$QuotaBucketCopyWith(_QuotaBucket value, $Res Function(_QuotaBucket) _then) = __$QuotaBucketCopyWithImpl;
@override @useResult
$Res call({
 String? keyId, String? ruleId, String metric, String window, double limit, double used, DateTime? resetsAt
});




}
/// @nodoc
class __$QuotaBucketCopyWithImpl<$Res>
    implements _$QuotaBucketCopyWith<$Res> {
  __$QuotaBucketCopyWithImpl(this._self, this._then);

  final _QuotaBucket _self;
  final $Res Function(_QuotaBucket) _then;

/// Create a copy of QuotaBucket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? keyId = freezed,Object? ruleId = freezed,Object? metric = null,Object? window = null,Object? limit = null,Object? used = null,Object? resetsAt = freezed,}) {
  return _then(_QuotaBucket(
keyId: freezed == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String?,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as String,window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as String,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as double,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ApiKey {

 String get id; bool get disabled; bool get isDefault; DateTime? get expiresAt; List<String> get rules;
/// Create a copy of ApiKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiKeyCopyWith<ApiKey> get copyWith => _$ApiKeyCopyWithImpl<ApiKey>(this as ApiKey, _$identity);

  /// Serializes this ApiKey to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiKey&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.rules, _this.rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiKey;
  return Object.hash(runtimeType,_this.id,_this.disabled,_this.isDefault,_this.expiresAt,const DeepCollectionEquality().hash(_this.rules));
}

@override
String toString() {
  final _this = this as ApiKey;
  return 'ApiKey(id: ${_this.id}, disabled: ${_this.disabled}, isDefault: ${_this.isDefault}, expiresAt: ${_this.expiresAt}, rules: ${_this.rules})';
}


}

/// @nodoc
abstract mixin class $ApiKeyCopyWith<$Res>  {
  factory $ApiKeyCopyWith(ApiKey value, $Res Function(ApiKey) _then) = _$ApiKeyCopyWithImpl;
@useResult
$Res call({
 String id, bool disabled, bool isDefault, DateTime? expiresAt, List<String> rules
});




}
/// @nodoc
class _$ApiKeyCopyWithImpl<$Res>
    implements $ApiKeyCopyWith<$Res> {
  _$ApiKeyCopyWithImpl(this._self, this._then);

  final ApiKey _self;
  final $Res Function(ApiKey) _then;

/// Create a copy of ApiKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? disabled = null,Object? isDefault = null,Object? expiresAt = freezed,Object? rules = null,}) {
  return _then(ApiKey(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiKey].
extension ApiKeyPatterns on ApiKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiKey value)  $default,){
final _that = this;
switch (_that) {
case _ApiKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiKey value)?  $default,){
final _that = this;
switch (_that) {
case _ApiKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool disabled,  bool isDefault,  DateTime? expiresAt,  List<String> rules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiKey() when $default != null:
return $default(_that.id,_that.disabled,_that.isDefault,_that.expiresAt,_that.rules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool disabled,  bool isDefault,  DateTime? expiresAt,  List<String> rules)  $default,) {final _that = this;
switch (_that) {
case _ApiKey():
return $default(_that.id,_that.disabled,_that.isDefault,_that.expiresAt,_that.rules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool disabled,  bool isDefault,  DateTime? expiresAt,  List<String> rules)?  $default,) {final _that = this;
switch (_that) {
case _ApiKey() when $default != null:
return $default(_that.id,_that.disabled,_that.isDefault,_that.expiresAt,_that.rules);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiKey extends ApiKey {
  const _ApiKey({required this.id, this.disabled = false, this.isDefault = false, this.expiresAt,  List<String> rules = const []}): _rules = rules,super._();
  factory _ApiKey.fromJson(Map<String, dynamic> json) => _$ApiKeyFromJson(json);

@override final  String id;
@override@JsonKey() final  bool disabled;
@override@JsonKey() final  bool isDefault;
@override final  DateTime? expiresAt;
 final  List<String> _rules;
@override@JsonKey() List<String> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}


/// Create a copy of ApiKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiKeyCopyWith<_ApiKey> get copyWith => __$ApiKeyCopyWithImpl<_ApiKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiKey&&(identical(other.id, id) || other.id == id)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&const DeepCollectionEquality().equals(other.rules, _rules));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,disabled,isDefault,expiresAt,const DeepCollectionEquality().hash(_rules));
}

@override
String toString() {
    return 'ApiKey(id: $id, disabled: $disabled, isDefault: $isDefault, expiresAt: $expiresAt, rules: $rules)';
}


}

/// @nodoc
abstract mixin class _$ApiKeyCopyWith<$Res> implements $ApiKeyCopyWith<$Res> {
  factory _$ApiKeyCopyWith(_ApiKey value, $Res Function(_ApiKey) _then) = __$ApiKeyCopyWithImpl;
@override @useResult
$Res call({
 String id, bool disabled, bool isDefault, DateTime? expiresAt, List<String> rules
});




}
/// @nodoc
class __$ApiKeyCopyWithImpl<$Res>
    implements _$ApiKeyCopyWith<$Res> {
  __$ApiKeyCopyWithImpl(this._self, this._then);

  final _ApiKey _self;
  final $Res Function(_ApiKey) _then;

/// Create a copy of ApiKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? disabled = null,Object? isDefault = null,Object? expiresAt = freezed,Object? rules = null,}) {
  return _then(_ApiKey(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Snapshot {

 DateTime get at; List<QuotaBucket> get buckets; List<ApiKey> get keys;
/// Create a copy of Snapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SnapshotCopyWith<Snapshot> get copyWith => _$SnapshotCopyWithImpl<Snapshot>(this as Snapshot, _$identity);

  /// Serializes this Snapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Snapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Snapshot&&(identical(other.at, _this.at) || other.at == _this.at)&&const DeepCollectionEquality().equals(other.buckets, _this.buckets)&&const DeepCollectionEquality().equals(other.keys, _this.keys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Snapshot;
  return Object.hash(runtimeType,_this.at,const DeepCollectionEquality().hash(_this.buckets),const DeepCollectionEquality().hash(_this.keys));
}

@override
String toString() {
  final _this = this as Snapshot;
  return 'Snapshot(at: ${_this.at}, buckets: ${_this.buckets}, keys: ${_this.keys})';
}


}

/// @nodoc
abstract mixin class $SnapshotCopyWith<$Res>  {
  factory $SnapshotCopyWith(Snapshot value, $Res Function(Snapshot) _then) = _$SnapshotCopyWithImpl;
@useResult
$Res call({
 DateTime at, List<QuotaBucket> buckets, List<ApiKey> keys
});




}
/// @nodoc
class _$SnapshotCopyWithImpl<$Res>
    implements $SnapshotCopyWith<$Res> {
  _$SnapshotCopyWithImpl(this._self, this._then);

  final Snapshot _self;
  final $Res Function(Snapshot) _then;

/// Create a copy of Snapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = null,Object? buckets = null,Object? keys = null,}) {
  return _then(Snapshot(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as List<QuotaBucket>,keys: null == keys ? _self.keys : keys // ignore: cast_nullable_to_non_nullable
as List<ApiKey>,
  ));
}

}


/// Adds pattern-matching-related methods to [Snapshot].
extension SnapshotPatterns on Snapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Snapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Snapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Snapshot value)  $default,){
final _that = this;
switch (_that) {
case _Snapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Snapshot value)?  $default,){
final _that = this;
switch (_that) {
case _Snapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime at,  List<QuotaBucket> buckets,  List<ApiKey> keys)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Snapshot() when $default != null:
return $default(_that.at,_that.buckets,_that.keys);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime at,  List<QuotaBucket> buckets,  List<ApiKey> keys)  $default,) {final _that = this;
switch (_that) {
case _Snapshot():
return $default(_that.at,_that.buckets,_that.keys);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime at,  List<QuotaBucket> buckets,  List<ApiKey> keys)?  $default,) {final _that = this;
switch (_that) {
case _Snapshot() when $default != null:
return $default(_that.at,_that.buckets,_that.keys);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Snapshot extends Snapshot {
  const _Snapshot({required this.at, required  List<QuotaBucket> buckets, required  List<ApiKey> keys}): _buckets = buckets,_keys = keys,super._();
  factory _Snapshot.fromJson(Map<String, dynamic> json) => _$SnapshotFromJson(json);

@override final  DateTime at;
 final  List<QuotaBucket> _buckets;
@override List<QuotaBucket> get buckets {
  if (_buckets is EqualUnmodifiableListView) return _buckets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_buckets);
}

 final  List<ApiKey> _keys;
@override List<ApiKey> get keys {
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keys);
}


/// Create a copy of Snapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SnapshotCopyWith<_Snapshot> get copyWith => __$SnapshotCopyWithImpl<_Snapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Snapshot&&(identical(other.at, at) || other.at == at)&&const DeepCollectionEquality().equals(other.buckets, _buckets)&&const DeepCollectionEquality().equals(other.keys, _keys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,at,const DeepCollectionEquality().hash(_buckets),const DeepCollectionEquality().hash(_keys));
}

@override
String toString() {
    return 'Snapshot(at: $at, buckets: $buckets, keys: $keys)';
}


}

/// @nodoc
abstract mixin class _$SnapshotCopyWith<$Res> implements $SnapshotCopyWith<$Res> {
  factory _$SnapshotCopyWith(_Snapshot value, $Res Function(_Snapshot) _then) = __$SnapshotCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, List<QuotaBucket> buckets, List<ApiKey> keys
});




}
/// @nodoc
class __$SnapshotCopyWithImpl<$Res>
    implements _$SnapshotCopyWith<$Res> {
  __$SnapshotCopyWithImpl(this._self, this._then);

  final _Snapshot _self;
  final $Res Function(_Snapshot) _then;

/// Create a copy of Snapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? buckets = null,Object? keys = null,}) {
  return _then(_Snapshot(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,buckets: null == buckets ? _self._buckets : buckets // ignore: cast_nullable_to_non_nullable
as List<QuotaBucket>,keys: null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<ApiKey>,
  ));
}


}

// dart format on
