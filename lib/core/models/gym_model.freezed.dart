// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gym_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GymModel {

 int get id; String get name; String? get address; String? get phone; String? get email; String? get logo; String? get contactPerson; String? get description; bool? get isActive; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of GymModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymModelCopyWith<GymModel> get copyWith => _$GymModelCopyWithImpl<GymModel>(this as GymModel, _$identity);

  /// Serializes this GymModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.contactPerson, contactPerson) || other.contactPerson == contactPerson)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,phone,email,logo,contactPerson,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'GymModel(id: $id, name: $name, address: $address, phone: $phone, email: $email, logo: $logo, contactPerson: $contactPerson, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $GymModelCopyWith<$Res>  {
  factory $GymModelCopyWith(GymModel value, $Res Function(GymModel) _then) = _$GymModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? address, String? phone, String? email, String? logo, String? contactPerson, String? description, bool? isActive, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$GymModelCopyWithImpl<$Res>
    implements $GymModelCopyWith<$Res> {
  _$GymModelCopyWithImpl(this._self, this._then);

  final GymModel _self;
  final $Res Function(GymModel) _then;

/// Create a copy of GymModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? phone = freezed,Object? email = freezed,Object? logo = freezed,Object? contactPerson = freezed,Object? description = freezed,Object? isActive = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,contactPerson: freezed == contactPerson ? _self.contactPerson : contactPerson // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GymModel].
extension GymModelPatterns on GymModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GymModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GymModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GymModel value)  $default,){
final _that = this;
switch (_that) {
case _GymModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GymModel value)?  $default,){
final _that = this;
switch (_that) {
case _GymModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? address,  String? phone,  String? email,  String? logo,  String? contactPerson,  String? description,  bool? isActive,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GymModel() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.phone,_that.email,_that.logo,_that.contactPerson,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? address,  String? phone,  String? email,  String? logo,  String? contactPerson,  String? description,  bool? isActive,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GymModel():
return $default(_that.id,_that.name,_that.address,_that.phone,_that.email,_that.logo,_that.contactPerson,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? address,  String? phone,  String? email,  String? logo,  String? contactPerson,  String? description,  bool? isActive,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GymModel() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.phone,_that.email,_that.logo,_that.contactPerson,_that.description,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GymModel implements GymModel {
  const _GymModel({required this.id, required this.name, this.address, this.phone, this.email, this.logo, this.contactPerson, this.description, this.isActive, this.createdAt, this.updatedAt});
  factory _GymModel.fromJson(Map<String, dynamic> json) => _$GymModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? address;
@override final  String? phone;
@override final  String? email;
@override final  String? logo;
@override final  String? contactPerson;
@override final  String? description;
@override final  bool? isActive;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of GymModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GymModelCopyWith<_GymModel> get copyWith => __$GymModelCopyWithImpl<_GymModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GymModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GymModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.contactPerson, contactPerson) || other.contactPerson == contactPerson)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,phone,email,logo,contactPerson,description,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'GymModel(id: $id, name: $name, address: $address, phone: $phone, email: $email, logo: $logo, contactPerson: $contactPerson, description: $description, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GymModelCopyWith<$Res> implements $GymModelCopyWith<$Res> {
  factory _$GymModelCopyWith(_GymModel value, $Res Function(_GymModel) _then) = __$GymModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? address, String? phone, String? email, String? logo, String? contactPerson, String? description, bool? isActive, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$GymModelCopyWithImpl<$Res>
    implements _$GymModelCopyWith<$Res> {
  __$GymModelCopyWithImpl(this._self, this._then);

  final _GymModel _self;
  final $Res Function(_GymModel) _then;

/// Create a copy of GymModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? phone = freezed,Object? email = freezed,Object? logo = freezed,Object? contactPerson = freezed,Object? description = freezed,Object? isActive = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_GymModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,contactPerson: freezed == contactPerson ? _self.contactPerson : contactPerson // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
