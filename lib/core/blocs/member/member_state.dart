import 'package:gym_management_app/core/models/member_model.dart';

abstract class MemberState {
  const MemberState();
}

class MemberInitial extends MemberState {
  const MemberInitial();
}

class MemberLoading extends MemberState {
  const MemberLoading();
}

class MemberLoaded extends MemberState {
  final List<MemberModel> members;
  const MemberLoaded(this.members);
}

class MemberDetailLoaded extends MemberState {
  final MemberModel member;
  const MemberDetailLoaded(this.member);
}

class MemberSuccess extends MemberState {
  final String message;
  const MemberSuccess(this.message);
}

class MemberError extends MemberState {
  final String message;
  const MemberError(this.message);
}
