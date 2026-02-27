// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gym_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GymState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymState()';
}


}

/// @nodoc
class $GymStateCopyWith<$Res>  {
$GymStateCopyWith(GymState _, $Res Function(GymState) __);
}


/// Adds pattern-matching-related methods to [GymState].
extension GymStatePatterns on GymState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GymInitial value)?  initial,TResult Function( GymLoading value)?  loading,TResult Function( GymLoaded value)?  loaded,TResult Function( GymError value)?  error,TResult Function( GymNeedsSelection value)?  needsSelection,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GymInitial() when initial != null:
return initial(_that);case GymLoading() when loading != null:
return loading(_that);case GymLoaded() when loaded != null:
return loaded(_that);case GymError() when error != null:
return error(_that);case GymNeedsSelection() when needsSelection != null:
return needsSelection(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GymInitial value)  initial,required TResult Function( GymLoading value)  loading,required TResult Function( GymLoaded value)  loaded,required TResult Function( GymError value)  error,required TResult Function( GymNeedsSelection value)  needsSelection,}){
final _that = this;
switch (_that) {
case GymInitial():
return initial(_that);case GymLoading():
return loading(_that);case GymLoaded():
return loaded(_that);case GymError():
return error(_that);case GymNeedsSelection():
return needsSelection(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GymInitial value)?  initial,TResult? Function( GymLoading value)?  loading,TResult? Function( GymLoaded value)?  loaded,TResult? Function( GymError value)?  error,TResult? Function( GymNeedsSelection value)?  needsSelection,}){
final _that = this;
switch (_that) {
case GymInitial() when initial != null:
return initial(_that);case GymLoading() when loading != null:
return loading(_that);case GymLoaded() when loaded != null:
return loaded(_that);case GymError() when error != null:
return error(_that);case GymNeedsSelection() when needsSelection != null:
return needsSelection(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<GymModel> availableGyms,  GymModel? selectedGym)?  loaded,TResult Function( String message)?  error,TResult Function( List<GymModel> availableGyms)?  needsSelection,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GymInitial() when initial != null:
return initial();case GymLoading() when loading != null:
return loading();case GymLoaded() when loaded != null:
return loaded(_that.availableGyms,_that.selectedGym);case GymError() when error != null:
return error(_that.message);case GymNeedsSelection() when needsSelection != null:
return needsSelection(_that.availableGyms);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<GymModel> availableGyms,  GymModel? selectedGym)  loaded,required TResult Function( String message)  error,required TResult Function( List<GymModel> availableGyms)  needsSelection,}) {final _that = this;
switch (_that) {
case GymInitial():
return initial();case GymLoading():
return loading();case GymLoaded():
return loaded(_that.availableGyms,_that.selectedGym);case GymError():
return error(_that.message);case GymNeedsSelection():
return needsSelection(_that.availableGyms);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<GymModel> availableGyms,  GymModel? selectedGym)?  loaded,TResult? Function( String message)?  error,TResult? Function( List<GymModel> availableGyms)?  needsSelection,}) {final _that = this;
switch (_that) {
case GymInitial() when initial != null:
return initial();case GymLoading() when loading != null:
return loading();case GymLoaded() when loaded != null:
return loaded(_that.availableGyms,_that.selectedGym);case GymError() when error != null:
return error(_that.message);case GymNeedsSelection() when needsSelection != null:
return needsSelection(_that.availableGyms);case _:
  return null;

}
}

}

/// @nodoc


class GymInitial implements GymState {
  const GymInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymState.initial()';
}


}




/// @nodoc


class GymLoading implements GymState {
  const GymLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GymState.loading()';
}


}




/// @nodoc


class GymLoaded implements GymState {
  const GymLoaded({required final  List<GymModel> availableGyms, this.selectedGym}): _availableGyms = availableGyms;
  

 final  List<GymModel> _availableGyms;
 List<GymModel> get availableGyms {
  if (_availableGyms is EqualUnmodifiableListView) return _availableGyms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableGyms);
}

 final  GymModel? selectedGym;

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymLoadedCopyWith<GymLoaded> get copyWith => _$GymLoadedCopyWithImpl<GymLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymLoaded&&const DeepCollectionEquality().equals(other._availableGyms, _availableGyms)&&(identical(other.selectedGym, selectedGym) || other.selectedGym == selectedGym));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_availableGyms),selectedGym);

@override
String toString() {
  return 'GymState.loaded(availableGyms: $availableGyms, selectedGym: $selectedGym)';
}


}

/// @nodoc
abstract mixin class $GymLoadedCopyWith<$Res> implements $GymStateCopyWith<$Res> {
  factory $GymLoadedCopyWith(GymLoaded value, $Res Function(GymLoaded) _then) = _$GymLoadedCopyWithImpl;
@useResult
$Res call({
 List<GymModel> availableGyms, GymModel? selectedGym
});


$GymModelCopyWith<$Res>? get selectedGym;

}
/// @nodoc
class _$GymLoadedCopyWithImpl<$Res>
    implements $GymLoadedCopyWith<$Res> {
  _$GymLoadedCopyWithImpl(this._self, this._then);

  final GymLoaded _self;
  final $Res Function(GymLoaded) _then;

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? availableGyms = null,Object? selectedGym = freezed,}) {
  return _then(GymLoaded(
availableGyms: null == availableGyms ? _self._availableGyms : availableGyms // ignore: cast_nullable_to_non_nullable
as List<GymModel>,selectedGym: freezed == selectedGym ? _self.selectedGym : selectedGym // ignore: cast_nullable_to_non_nullable
as GymModel?,
  ));
}

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GymModelCopyWith<$Res>? get selectedGym {
    if (_self.selectedGym == null) {
    return null;
  }

  return $GymModelCopyWith<$Res>(_self.selectedGym!, (value) {
    return _then(_self.copyWith(selectedGym: value));
  });
}
}

/// @nodoc


class GymError implements GymState {
  const GymError(this.message);
  

 final  String message;

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymErrorCopyWith<GymError> get copyWith => _$GymErrorCopyWithImpl<GymError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'GymState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $GymErrorCopyWith<$Res> implements $GymStateCopyWith<$Res> {
  factory $GymErrorCopyWith(GymError value, $Res Function(GymError) _then) = _$GymErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$GymErrorCopyWithImpl<$Res>
    implements $GymErrorCopyWith<$Res> {
  _$GymErrorCopyWithImpl(this._self, this._then);

  final GymError _self;
  final $Res Function(GymError) _then;

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(GymError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class GymNeedsSelection implements GymState {
  const GymNeedsSelection(final  List<GymModel> availableGyms): _availableGyms = availableGyms;
  

 final  List<GymModel> _availableGyms;
 List<GymModel> get availableGyms {
  if (_availableGyms is EqualUnmodifiableListView) return _availableGyms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableGyms);
}


/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymNeedsSelectionCopyWith<GymNeedsSelection> get copyWith => _$GymNeedsSelectionCopyWithImpl<GymNeedsSelection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymNeedsSelection&&const DeepCollectionEquality().equals(other._availableGyms, _availableGyms));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_availableGyms));

@override
String toString() {
  return 'GymState.needsSelection(availableGyms: $availableGyms)';
}


}

/// @nodoc
abstract mixin class $GymNeedsSelectionCopyWith<$Res> implements $GymStateCopyWith<$Res> {
  factory $GymNeedsSelectionCopyWith(GymNeedsSelection value, $Res Function(GymNeedsSelection) _then) = _$GymNeedsSelectionCopyWithImpl;
@useResult
$Res call({
 List<GymModel> availableGyms
});




}
/// @nodoc
class _$GymNeedsSelectionCopyWithImpl<$Res>
    implements $GymNeedsSelectionCopyWith<$Res> {
  _$GymNeedsSelectionCopyWithImpl(this._self, this._then);

  final GymNeedsSelection _self;
  final $Res Function(GymNeedsSelection) _then;

/// Create a copy of GymState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? availableGyms = null,}) {
  return _then(GymNeedsSelection(
null == availableGyms ? _self._availableGyms : availableGyms // ignore: cast_nullable_to_non_nullable
as List<GymModel>,
  ));
}


}

// dart format on
