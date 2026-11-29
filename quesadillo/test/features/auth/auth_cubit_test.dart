import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/auth/auth_repository.dart';

class MockAuthRepository() extends Mock implements AuthRepository;

void main() {
  group('AuthCubit', () {
    late AuthRepository repository;

    setUp(() {
      repository = MockAuthRepository();
      when(() => repository.isSignedInStream)
          .thenAnswer((_) => const Stream.empty());
      when(() => repository.isSignedIn).thenReturn(false);
      when(() => repository.userId).thenReturn('uid-1');
      when(() => repository.userEmail).thenReturn('jan@example.com');
    });

    test('has AuthStateSignedOut as the initial state', () {
      expect(AuthCubit(authRepository: repository).state, AuthStateSignedOut());
    });

    blocTest<AuthCubit, AuthState>(
      'emits AuthStateSignedIn after correct sign in',
      build: () {
        when(() => repository.signIn(any(), any()))
            .thenAnswer((_) async => SignInResult.success);
        when(() => repository.isSignedIn).thenReturn(true);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signIn('jan@example.com', 'haslo123'),
      expect: () => [
        AuthStateSigningIn(),
        AuthStateSignedIn(userId: 'uid-1', email: 'jan@example.com'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'shows one message for wrong e-mail or password',
      build: () {
        when(() => repository.signIn(any(), any()))
            .thenAnswer((_) async => SignInResult.invalidCredentials);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signIn('jan@example.com', 'zle'),
      expect: () => [
        AuthStateSigningIn(),
        AuthStateSignedOut(error: 'Nieprawidłowy e-mail lub hasło.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'shows message when e-mail is already used',
      build: () {
        when(() => repository.signUp(any(), any()))
            .thenAnswer((_) async => SignUpResult.emailAlreadyInUse);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signUp('jan@example.com', 'haslo123'),
      expect: () => [
        AuthStateSigningIn(),
        AuthStateSignedOut(error: 'Konto z tym e-mailem już istnieje.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'clearError removes the message',
      build: () => AuthCubit(authRepository: repository),
      seed: () => AuthStateSignedOut(error: 'Brak połączenia z internetem.'),
      act: (cubit) => cubit.clearError(),
      expect: () => [AuthStateSignedOut()],
    );

    blocTest<AuthCubit, AuthState>(
      'calls AuthRepository.signOut on signOut()',
      build: () {
        when(() => repository.signOut()).thenAnswer((_) async {});
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signOut(),
      verify: (_) => verify(() => repository.signOut()).called(1),
    );
  });
}
