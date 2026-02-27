import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/repositories/api_repository.dart';

class UserManagementRepository {
  final ApiRepository _apiRepository;

  UserManagementRepository(this._apiRepository);

  Future<List<UserModel>> getUsers(String role, String gymId) async {
    final response = await _apiRepository.get('/users/gym-$role/$gymId');
    final List<dynamic> jsonList = response['data'] as List? ?? [];
    return jsonList
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createUser(
    String role,
    String gymId,
    Map<String, dynamic> data,
  ) async {
    await _apiRepository.post(
      '/users/gym-$role/$gymId',
      body: data,
    );
    return;
  }

  Future<UserModel> updateUser(
    String role,
    String gymId,
    String userId,
    Map<String, dynamic> data,
  ) async {
    final response = await _apiRepository.put(
      '/users/gym-$role/$gymId/$userId',
      body: data,
    );
    return UserModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteUser(String role, String gymId, String userId) async {
    await _apiRepository.delete('/users/gym-$role/$gymId/$userId');
  }
}
