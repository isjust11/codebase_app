import 'package:codebase_app/features/auth/data/models/auth_model.dart';
import 'package:codebase_app/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<AuthModel> call({
    required String username,
    required String password,
  }) {
    return repository.login({'username': username, 'password': password});
  }
}
