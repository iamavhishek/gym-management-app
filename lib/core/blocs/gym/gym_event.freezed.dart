// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gym_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GymEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymEvent()';
}


}

/// @nodoc
class $GymEventCopyWith<$Res>  {
$GymEventCopyWith(GymEvent _, $Res Function(GymEvent) __);
}


/// Adds pattern-matching-related methods to [GymEvent].
extension GymEventPatterns on GymEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GymStarted value)?  started,TResult Function( FetchMyGyms value)?  fetchMyGyms,TResult Function( SwitchGym value)?  switchGym,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GymStarted() when started != null:
return started(_that);case FetchMyGyms() when fetchMyGyms != null:
return fetchMyGyms(_that);case SwitchGym() when switchGym != null:
return switchGym(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GymStarted value)  started,required TResult Function( FetchMyGyms value)  fetchMyGyms,required TResult Function( SwitchGym value)  switchGym,}){
final _that = this;
switch (_that) {
case GymStarted():
return started(_that);case FetchMyGyms():
return fetchMyGyms(_that);case SwitchGym():
return switchGym(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GymStarted value)?  started,TResult? Function( FetchMyGyms value)?  fetchMyGyms,TResult? Function( SwitchGym value)?  switchGym,}){
final _that = this;
switch (_that) {
case GymStarted() when started != null:
return started(_that);case FetchMyGyms() when fetchMyGyms != null:
return fetchMyGyms(_that);case SwitchGym() when switchGym != null:
return switchGym(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  fetchMyGyms,TResult Function( GymModel gym)?  switchGym,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GymStarted() when started != null:
return started();case FetchMyGyms() when fetchMyGyms != null:
return fetchMyGyms();case SwitchGym() when switchGym != null:
return switchGym(_that.gym);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  fetchMyGyms,required TResult Function( GymModel gym)  switchGym,}) {final _that = this;
switch (_that) {
case GymStarted():
return started();case FetchMyGyms():
return fetchMyGyms();case SwitchGym():
return switchGym(_that.gym);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  fetchMyGyms,TResult? Function( GymModel gym)?  switchGym,}) {final _that = this;
switch (_that) {
case GymStarted() when started != null:
return started();case FetchMyGyms() when fetchMyGyms != null:
return fetchMyGyms();case SwitchGym() when switchGym != null:
return switchGym(_that.gym);case _:
  return null;

}
}

}

/// @nodoc


class GymStarted implements GymEvent {
  const GymStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymEvent.started()';
}


}




/// @nodoc


class FetchMyGyms implements GymEvent {
  const FetchMyGyms();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FetchMyGyms);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymEvent.fetchMyGyms()';
}


}




/// @nodoc


class SwitchGym implements GymEvent {
  const SwitchGym(this.gym);
  

 final  GymModel gym;

/// Create a copy of GymEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwitchGymCopyWith<SwitchGym> get copyWith => _$SwitchGymCopyWithImpl<SwitchGym>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SwitchGym&&(identical(other.gym, gym) || other.gym == gym));
}


@override
int get hashCode => Object.hash(runtimeType,gym);

@override
String toString() {
  return 'GymEvent.switchGym(gym: $gym)';
}


}

/// @nodoc
abstract mixin class $SwitchGymCopyWith<$Res> implements $GymEventCopyWith<$Res> {
  factory $SwitchGymCopyWith(SwitchGym value, $Res Function(SwitchGym) _then) = _$SwitchGymCopyWithImpl;
@useResult
$Res call({
 GymModel gym
});


$GymModelCopyWith<$Res> get gym;

}
/// @nodoc
class _$SwitchGymCopyWithImpl<$Res>
    implements $SwitchGymCopyWith<$Res> {
  _$SwitchGymCopyWithImpl(this._self, this._then);

  final SwitchGym _self;
  final $Res Function(SwitchGym) _then;

/// Create a copy of GymEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? gym = null,}) {
  return _then(SwitchGym(
null == gym ? _self.gym : gym // ignore: cast_nullable_to_non_nullable
as GymModel,
  ));
}

/// Create a copy of GymEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GymModelCopyWith<$Res> get gym {
  
  return $GymModelCopyWith<$Res>(_self.gym, (value) {
    return _then(_self.copyWith(gym: value));
  });
}
}

// dart format on
