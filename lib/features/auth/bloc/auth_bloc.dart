import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {

  final AuthRepository _repository =
  AuthRepository();

  AuthBloc() : super(AuthInitial()) {

    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
  }

  Future<void> _onLoginRequested(
      LoginRequested event,
      Emitter<AuthState> emit,
      ) async {

    emit(AuthLoading());

    try {

      await _repository.login(
        email: event.email,
        password: event.password,
      );

      emit(AuthSuccess());

    } catch (e) {

      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onSignupRequested(
      SignupRequested event,
      Emitter<AuthState> emit,
      ) async {

    emit(AuthLoading());

    try {

      await _repository.signup(
        name: event.name,
        email: event.email,
        password: event.password,
      );

      emit(AuthSuccess());

    } catch (e) {

      emit(AuthFailure(e.toString()));
    }
  }
}