import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quesadillo/features/auth/auth_repository.dart';

class AuthCubit({required final AuthRepository authRepository})
    extends Cubit<AuthState> {
  this : super(authRepository.currentState) {
    _subscription = authRepository.isSignedInStream.listen((isSignedIn) {
      emit(authRepository.currentState);
    });
  }

  StreamSubscription<bool>? _subscription;

  Future<void> signIn(String email, String password) async {
    emit(AuthStateSigningIn());
    try {
      final result = await authRepository.signIn(email, password);
      switch (result) {
        case SignInResult.success:
          emit(authRepository.currentState);
        case SignInResult.invalidEmail:
          emit(AuthStateSignedOut(error: 'Nieprawidłowy adres e-mail.'));
        case SignInResult.userDisabled:
          emit(AuthStateSignedOut(error: 'To konto jest zablokowane.'));
        case SignInResult.invalidCredentials:
          emit(AuthStateSignedOut(error: 'Nieprawidłowy e-mail lub hasło.'));
        case SignInResult.networkError:
          emit(AuthStateSignedOut(error: 'Brak połączenia z internetem.'));
      }
    } catch (_) {
      emit(AuthStateSignedOut(error: 'Coś poszło nie tak. Spróbuj ponownie.'));
    }
  }

  Future<void> signUp(String email, String password) async {
    emit(AuthStateSigningIn());
    try {
      final result = await authRepository.signUp(email, password);
      switch (result) {
        case SignUpResult.success:
          emit(authRepository.currentState);
        case SignUpResult.invalidEmail:
          emit(AuthStateSignedOut(error: 'Nieprawidłowy adres e-mail.'));
        case SignUpResult.emailAlreadyInUse:
          emit(AuthStateSignedOut(error: 'Konto z tym e-mailem już istnieje.'));
        case SignUpResult.weakPassword:
          emit(AuthStateSignedOut(error: 'Hasło jest za słabe.'));
        case SignUpResult.networkError:
          emit(AuthStateSignedOut(error: 'Brak połączenia z internetem.'));
      }
    } catch (_) {
      emit(AuthStateSignedOut(error: 'Coś poszło nie tak. Spróbuj ponownie.'));
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await authRepository.sendPasswordReset(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearError() {
    if (state is AuthStateSignedOut) {
      emit(AuthStateSignedOut());
    }
  }

  Future<void> signOut() => authRepository.signOut();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

extension on AuthRepository {
  AuthState get currentState => isSignedIn
      ? AuthStateSignedIn(userId: userId, email: userEmail)
      : AuthStateSignedOut();
}

sealed class AuthState() with Equatable;

class AuthStateSignedIn({
  required final String userId,
  required final String email,
}) extends AuthState {
  @override
  List<Object?> get props => [userId, email];
}

class AuthStateSigningIn() extends AuthState {
  @override
  List<Object?> get props => [];
}

class AuthStateSignedOut({final String? error}) extends AuthState {
  @override
  List<Object?> get props => [error];
}
