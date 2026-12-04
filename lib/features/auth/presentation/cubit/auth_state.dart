import 'package:equatable/equatable.dart';
import 'package:codebase_app/domain/data/models/user_model.dart';
import 'package:codebase_app/features/auth/data/models/auth_model.dart';
import 'package:codebase_app/features/auth/data/models/register_model.dart';
import 'package:codebase_app/features/auth/data/models/verify_pin_model.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final AuthModel auth;
  const AuthAuthenticated(this.auth);

  @override
  List<Object?> get props => [auth];
}

class AuthRegistered extends AuthState {
  final RegisterModel result;
  const AuthRegistered(this.result);

  @override
  List<Object?> get props => [result];
}

class AuthPinVerified extends AuthState {
  final VerifyPINModel result;
  const AuthPinVerified(this.result);

  @override
  List<Object?> get props => [result];
}

class AuthPinResent extends AuthState {
  final VerifyPINModel result;
  const AuthPinResent(this.result);

  @override
  List<Object?> get props => [result];
}

class AuthProfileLoaded extends AuthState {
  final UserModel? user;
  const AuthProfileLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthProfileUpdated extends AuthState {
  final UserModel user;
  const AuthProfileUpdated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}
