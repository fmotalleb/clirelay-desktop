// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Preferences {

 bool get monitor; int get minutes; int get threshold; bool get notify; List<Alert> get muted; bool get tray; bool get startup; bool get minimized; String get theme; bool get autoUpdates; bool get prerelease; String get source;
/// Create a copy of Preferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreferencesCopyWith<Preferences> get copyWith => _$PreferencesCopyWithImpl<Preferences>(this as Preferences, _$identity);

  /// Serializes this Preferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Preferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Preferences&&(identical(other.monitor, _this.monitor) || other.monitor == _this.monitor)&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.notify, _this.notify) || other.notify == _this.notify)&&const DeepCollectionEquality().equals(other.muted, _this.muted)&&(identical(other.tray, _this.tray) || other.tray == _this.tray)&&(identical(other.startup, _this.startup) || other.startup == _this.startup)&&(identical(other.minimized, _this.minimized) || other.minimized == _this.minimized)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.autoUpdates, _this.autoUpdates) || other.autoUpdates == _this.autoUpdates)&&(identical(other.prerelease, _this.prerelease) || other.prerelease == _this.prerelease)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Preferences;
  return Object.hash(runtimeType,_this.monitor,_this.minutes,_this.threshold,_this.notify,const DeepCollectionEquality().hash(_this.muted),_this.tray,_this.startup,_this.minimized,_this.theme,_this.autoUpdates,_this.prerelease,_this.source);
}

@override
String toString() {
  final _this = this as Preferences;
  return 'Preferences(monitor: ${_this.monitor}, minutes: ${_this.minutes}, threshold: ${_this.threshold}, notify: ${_this.notify}, muted: ${_this.muted}, tray: ${_this.tray}, startup: ${_this.startup}, minimized: ${_this.minimized}, theme: ${_this.theme}, autoUpdates: ${_this.autoUpdates}, prerelease: ${_this.prerelease}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $PreferencesCopyWith<$Res>  {
  factory $PreferencesCopyWith(Preferences value, $Res Function(Preferences) _then) = _$PreferencesCopyWithImpl;
@useResult
$Res call({
 bool monitor, int minutes, int threshold, bool notify, List<Alert> muted, bool tray, bool startup, bool minimized, String theme, bool autoUpdates, bool prerelease, String source
});




}
/// @nodoc
class _$PreferencesCopyWithImpl<$Res>
    implements $PreferencesCopyWith<$Res> {
  _$PreferencesCopyWithImpl(this._self, this._then);

  final Preferences _self;
  final $Res Function(Preferences) _then;

/// Create a copy of Preferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? monitor = null,Object? minutes = null,Object? threshold = null,Object? notify = null,Object? muted = null,Object? tray = null,Object? startup = null,Object? minimized = null,Object? theme = null,Object? autoUpdates = null,Object? prerelease = null,Object? source = null,}) {
  return _then(Preferences(
monitor: null == monitor ? _self.monitor : monitor // ignore: cast_nullable_to_non_nullable
as bool,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,notify: null == notify ? _self.notify : notify // ignore: cast_nullable_to_non_nullable
as bool,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as List<Alert>,tray: null == tray ? _self.tray : tray // ignore: cast_nullable_to_non_nullable
as bool,startup: null == startup ? _self.startup : startup // ignore: cast_nullable_to_non_nullable
as bool,minimized: null == minimized ? _self.minimized : minimized // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,autoUpdates: null == autoUpdates ? _self.autoUpdates : autoUpdates // ignore: cast_nullable_to_non_nullable
as bool,prerelease: null == prerelease ? _self.prerelease : prerelease // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Preferences].
extension PreferencesPatterns on Preferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Preferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Preferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Preferences value)  $default,){
final _that = this;
switch (_that) {
case _Preferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Preferences value)?  $default,){
final _that = this;
switch (_that) {
case _Preferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool monitor,  int minutes,  int threshold,  bool notify,  List<Alert> muted,  bool tray,  bool startup,  bool minimized,  String theme,  bool autoUpdates,  bool prerelease,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Preferences() when $default != null:
return $default(_that.monitor,_that.minutes,_that.threshold,_that.notify,_that.muted,_that.tray,_that.startup,_that.minimized,_that.theme,_that.autoUpdates,_that.prerelease,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool monitor,  int minutes,  int threshold,  bool notify,  List<Alert> muted,  bool tray,  bool startup,  bool minimized,  String theme,  bool autoUpdates,  bool prerelease,  String source)  $default,) {final _that = this;
switch (_that) {
case _Preferences():
return $default(_that.monitor,_that.minutes,_that.threshold,_that.notify,_that.muted,_that.tray,_that.startup,_that.minimized,_that.theme,_that.autoUpdates,_that.prerelease,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool monitor,  int minutes,  int threshold,  bool notify,  List<Alert> muted,  bool tray,  bool startup,  bool minimized,  String theme,  bool autoUpdates,  bool prerelease,  String source)?  $default,) {final _that = this;
switch (_that) {
case _Preferences() when $default != null:
return $default(_that.monitor,_that.minutes,_that.threshold,_that.notify,_that.muted,_that.tray,_that.startup,_that.minimized,_that.theme,_that.autoUpdates,_that.prerelease,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Preferences implements Preferences {
  const _Preferences({this.monitor = true, this.minutes = 5, this.threshold = 15, this.notify = true,  List<Alert> muted = const [], this.tray = true, this.startup = false, this.minimized = false, this.theme = 'system', this.autoUpdates = true, this.prerelease = false, this.source = 'https://api.github.com/repos/fmotalleb/clirelay-desktop/releases'}): _muted = muted;
  factory _Preferences.fromJson(Map<String, dynamic> json) => _$PreferencesFromJson(json);

@override@JsonKey() final  bool monitor;
@override@JsonKey() final  int minutes;
@override@JsonKey() final  int threshold;
@override@JsonKey() final  bool notify;
 final  List<Alert> _muted;
@override@JsonKey() List<Alert> get muted {
  if (_muted is EqualUnmodifiableListView) return _muted;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_muted);
}

@override@JsonKey() final  bool tray;
@override@JsonKey() final  bool startup;
@override@JsonKey() final  bool minimized;
@override@JsonKey() final  String theme;
@override@JsonKey() final  bool autoUpdates;
@override@JsonKey() final  bool prerelease;
@override@JsonKey() final  String source;

/// Create a copy of Preferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreferencesCopyWith<_Preferences> get copyWith => __$PreferencesCopyWithImpl<_Preferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Preferences&&(identical(other.monitor, monitor) || other.monitor == monitor)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.notify, notify) || other.notify == notify)&&const DeepCollectionEquality().equals(other.muted, _muted)&&(identical(other.tray, tray) || other.tray == tray)&&(identical(other.startup, startup) || other.startup == startup)&&(identical(other.minimized, minimized) || other.minimized == minimized)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.autoUpdates, autoUpdates) || other.autoUpdates == autoUpdates)&&(identical(other.prerelease, prerelease) || other.prerelease == prerelease)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,monitor,minutes,threshold,notify,const DeepCollectionEquality().hash(_muted),tray,startup,minimized,theme,autoUpdates,prerelease,source);
}

@override
String toString() {
    return 'Preferences(monitor: $monitor, minutes: $minutes, threshold: $threshold, notify: $notify, muted: $muted, tray: $tray, startup: $startup, minimized: $minimized, theme: $theme, autoUpdates: $autoUpdates, prerelease: $prerelease, source: $source)';
}


}

/// @nodoc
abstract mixin class _$PreferencesCopyWith<$Res> implements $PreferencesCopyWith<$Res> {
  factory _$PreferencesCopyWith(_Preferences value, $Res Function(_Preferences) _then) = __$PreferencesCopyWithImpl;
@override @useResult
$Res call({
 bool monitor, int minutes, int threshold, bool notify, List<Alert> muted, bool tray, bool startup, bool minimized, String theme, bool autoUpdates, bool prerelease, String source
});




}
/// @nodoc
class __$PreferencesCopyWithImpl<$Res>
    implements _$PreferencesCopyWith<$Res> {
  __$PreferencesCopyWithImpl(this._self, this._then);

  final _Preferences _self;
  final $Res Function(_Preferences) _then;

/// Create a copy of Preferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? monitor = null,Object? minutes = null,Object? threshold = null,Object? notify = null,Object? muted = null,Object? tray = null,Object? startup = null,Object? minimized = null,Object? theme = null,Object? autoUpdates = null,Object? prerelease = null,Object? source = null,}) {
  return _then(_Preferences(
monitor: null == monitor ? _self.monitor : monitor // ignore: cast_nullable_to_non_nullable
as bool,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,notify: null == notify ? _self.notify : notify // ignore: cast_nullable_to_non_nullable
as bool,muted: null == muted ? _self._muted : muted // ignore: cast_nullable_to_non_nullable
as List<Alert>,tray: null == tray ? _self.tray : tray // ignore: cast_nullable_to_non_nullable
as bool,startup: null == startup ? _self.startup : startup // ignore: cast_nullable_to_non_nullable
as bool,minimized: null == minimized ? _self.minimized : minimized // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,autoUpdates: null == autoUpdates ? _self.autoUpdates : autoUpdates // ignore: cast_nullable_to_non_nullable
as bool,prerelease: null == prerelease ? _self.prerelease : prerelease // ignore: cast_nullable_to_non_nullable
as bool,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
