import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/auth_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

class LoginRequested extends AuthEvent {
  final String usernameOrEmail;
  final String password;
  const LoginRequested({required this.usernameOrEmail, required this.password});

  @override
  List<Object> get props => [usernameOrEmail, password];
}

class SignupRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;
  final String? referralCode;
  const SignupRequested({
    required this.username,
    required this.email,
    required this.password,
    this.referralCode,
  });

  @override
  List<Object> get props => [username, email, password, referralCode ?? ''];
}

// STATES
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String message;
  const AuthSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class AuthFailure extends AuthState {
  final String error;
  const AuthFailure(this.error);
  @override
  List<Object> get props => [error];
}

// BLOC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc({required AuthRepository repository})
    : _repository = repository,
      super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.login(event.usernameOrEmail, event.password);
      emit(const AuthSuccess("Login Success"));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceFirst("Exception", '')));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.signup(
        username: event.username,
        email: event.email,
        password: event.password,
        referralCode: event.referralCode,
      );
      emit(const AuthSuccess("Account created! Please login."));
    } catch (e) {
      emit(AuthFailure(e.toString().replaceFirst("Exception", '')));
    }
  }
}
