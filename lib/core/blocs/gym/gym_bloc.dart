import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/blocs/gym/gym_event.dart';
import 'package:gym_management_app/core/blocs/gym/gym_state.dart';
import 'package:gym_management_app/core/repositories/gym_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

class GymBloc extends Bloc<GymEvent, GymState> {
  final GymRepository _gymRepository;

  GymBloc(this._gymRepository) : super(const GymState.initial()) {
    on<GymEvent>((event, emit) async {
      await event.when(
        started: () async {
          add(const GymEvent.fetchMyGyms());
        },
        fetchMyGyms: () async {
          emit(const GymState.loading());
          try {
            final availableGyms = await _gymRepository.getMyGyms();
            if (availableGyms.isEmpty) {
              emit(const GymState.error('No gyms found for this account.'));
              return;
            }

            final selectedId = await _gymRepository.getSelectedGymId();
            final selectedGym = availableGyms.firstWhere(
              (g) => g.id.toString() == selectedId,
              orElse: () => availableGyms.first,
            );

            if (selectedId == null && availableGyms.length > 1) {
              emit(GymState.needsSelection(availableGyms));
            } else {
              if (selectedId == null) {
                await _gymRepository.setSelectedGymId(selectedGym.id);
              }
              emit(
                GymState.loaded(
                  availableGyms: availableGyms,
                  selectedGym: selectedGym,
                ),
              );
            }
          } catch (e, s) {
            print(s);
            GymLogger.error('Fetch gyms failed', error: e);
            emit(GymState.error(e.toString()));
          }
        },
        switchGym: (gym) async {
          try {
            await _gymRepository.setSelectedGymId(gym.id);
            state.maybeWhen(
              loaded: (availableGyms, selectedGym) {
                emit(
                  GymState.loaded(
                    availableGyms: availableGyms,
                    selectedGym: gym,
                  ),
                );
              },
              needsSelection: (availableGyms) {
                emit(
                  GymState.loaded(
                    availableGyms: availableGyms,
                    selectedGym: gym,
                  ),
                );
              },
              orElse: () {},
            );
          } catch (e) {
            GymLogger.error('Switch gym failed', error: e);
            emit(GymState.error(e.toString()));
          }
        },
      );
    });
  }
}
