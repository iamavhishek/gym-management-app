import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/blocs/member/member_event.dart';
import 'package:gym_management_app/core/blocs/member/member_state.dart';
import 'package:gym_management_app/core/repositories/member_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

class MemberBloc extends Bloc<MemberEvent, MemberState> {
  final MemberRepository _memberRepository;

  MemberBloc(this._memberRepository) : super(const MemberInitial()) {
    on<FetchMembers>((event, emit) async {
      emit(const MemberLoading());
      try {
        final members = await _memberRepository.getMembers(
          page: event.page,
          limit: event.limit,
        );
        emit(MemberLoaded(members));
      } catch (e) {
        GymLogger.error('Fetch members failed', error: e);
        emit(MemberError(e.toString()));
      }
    });

    on<FetchMemberDetails>((event, emit) async {
      emit(const MemberLoading());
      try {
        final member = await _memberRepository.getMemberById(event.id);
        emit(MemberDetailLoaded(member));
      } catch (e) {
        GymLogger.error('Fetch member details failed', error: e);
        emit(MemberError(e.toString()));
      }
    });

    on<CreateMember>((event, emit) async {
      emit(const MemberLoading());
      try {
        await _memberRepository.createMember(event.data);
        emit(const MemberSuccess('Member created successfully'));
      } catch (e) {
        GymLogger.error('Create member failed', error: e);
        emit(MemberError(e.toString()));
      }
    });

    on<UpdateMember>((event, emit) async {
      emit(const MemberLoading());
      try {
        await _memberRepository.updateMember(event.id, event.data);
        emit(const MemberSuccess('Member updated successfully'));
      } catch (e) {
        GymLogger.error('Update member failed', error: e);
        emit(MemberError(e.toString()));
      }
    });

    on<FetchClients>((event, emit) async {
      emit(const MemberLoading());
      try {
        final members = await _memberRepository.getTrainerClients();
        emit(MemberLoaded(members));
      } catch (e) {
        GymLogger.error('Fetch clients failed', error: e);
        emit(MemberError(e.toString()));
      }
    });
  }
}
