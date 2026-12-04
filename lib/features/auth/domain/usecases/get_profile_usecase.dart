import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/features/auth/domain/repositories/auth_repository.dart';

class GetProfileUseCase {
  final AuthRepository repository;
  GetProfileUseCase(this.repository);

  Future<UserModel?> call() => repository.getProfile();
}
