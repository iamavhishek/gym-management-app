import 'package:gym_management_app/core/models/trainer_model.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';

class TrainerRepository {
  final ApiRepository _apiRepository;

  TrainerRepository(this._apiRepository);

  Future<List<TrainerModel>> getTrainers() async {
    final response = await _apiRepository.get('/trainers');
    final List<dynamic> jsonList = response['data'] as List? ?? [];
    return jsonList
        .map((e) => TrainerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TrainerModel> getTrainerById(String id) async {
    final response = await _apiRepository.get('/trainers/$id');
    return TrainerModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> createTrainer(Map<String, dynamic> data) async {
    await _apiRepository.post('/trainers', body: data);
  }

  Future<void> updateTrainer(String id, Map<String, dynamic> data) async {
    await _apiRepository.put('/trainers/$id', body: data);
  }

  Future<void> deleteTrainer(String id) async {
    await _apiRepository.delete('/trainers/$id');
  }
}
