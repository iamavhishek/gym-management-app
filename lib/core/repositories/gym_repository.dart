import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/gym_model.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';
import 'package:gym_management_app/core/repositories/storage_repository.dart';

class GymRepository {
  final ApiRepository _apiRepository;
  final StorageRepository _storageRepository;

  GymRepository(this._apiRepository, this._storageRepository);

  Future<List<GymModel>> getMyGyms() async {
    final response = await _apiRepository.get('/gyms/my-gyms');
    final data = response['data'] as Map<String, dynamic>?;
    final List<dynamic> jsonList = data?['items'] as List? ?? [];
    return jsonList
        .map((e) => GymModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<GymModel> getGymById(String id) async {
    final response = await _apiRepository.get('/gyms/$id');
    return GymModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> setSelectedGymId(int id) async {
    await _storageRepository.setString(
      AppConstants.selectedGymIdKey,
      id.toString(),
    );
  }

  Future<String?> getSelectedGymId() async {
    return await _storageRepository.getString(AppConstants.selectedGymIdKey);
  }
}
