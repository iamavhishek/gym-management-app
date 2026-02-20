abstract class MemberEvent {
  const MemberEvent();
}

class FetchMembers extends MemberEvent {
  final int page;
  final int limit;
  const FetchMembers({this.page = 1, this.limit = 20});
}

class FetchMemberDetails extends MemberEvent {
  final String id;
  const FetchMemberDetails(this.id);
}

class CreateMember extends MemberEvent {
  final Map<String, dynamic> data;
  const CreateMember(this.data);
}

class UpdateMember extends MemberEvent {
  final String id;
  final Map<String, dynamic> data;
  const UpdateMember({required this.id, required this.data});
}

class FetchClients extends MemberEvent {
  const FetchClients();
}
