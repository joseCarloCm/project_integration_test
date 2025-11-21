import 'package:bloc_test/bloc_test.dart';
import 'package:failures/failures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/presentation/cubit/login_cubit.dart';
import 'package:test_integration/features/repository/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('LoginCubit', () {
    late MockAuthRepository mockAuthRepository;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
    });

    LoginCubit buildCubit() {
      return LoginCubit(authRepository: mockAuthRepository);
    }

    group('constructor', () {
      test('funciona correctamente', () {
        expect(() => buildCubit(), returnsNormally);
      });

      test('tiene el estado inicial correcto', () {
        expect(
          buildCubit().state,
          equals(const LoginState()),
        );
      });
    });

    group('login', () {
      blocTest<LoginCubit, LoginState>(
        'emite [cargando, éxito] cuando el login es exitoso',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => const Result.ok(unit));
        },
        act: (cubit) => cubit.login(
          username: 'testuser',
          password: 'testpass',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(status: LoginStatus.success),
        ],
        verify: (_) {
          verify(() => mockAuthRepository.login(
                username: 'testuser',
                password: 'testpass',
              )).called(1);
        },
      );

      blocTest<LoginCubit, LoginState>(
        'emite [cargando, fallo] cuando el login falla con ResultFailure',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                    username: any(named: 'username'),
                    password: any(named: 'password'),
                  ))
              .thenAnswer((_) async =>
                  Result.err(ResultFailure('Authentication failed')));
        },
        act: (cubit) => cubit.login(
          username: 'wronguser',
          password: 'wrongpass',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(
            status: LoginStatus.failure,
            message: 'Authentication failed',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emite [cargando, fallo] con mensaje genérico cuando el login falla con otro tipo de fallo',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => Result.err(SocketFailure()));
        },
        act: (cubit) => cubit.login(
          username: 'user',
          password: 'pass',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(
            status: LoginStatus.failure,
            message: 'Ocurrio un error inesperado',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emite [cargando, fallo] con mensaje genérico cuando el login falla con RequestFailure',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => Result.err(RequestFailure()));
        },
        act: (cubit) => cubit.login(
          username: 'user',
          password: 'pass',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(
            status: LoginStatus.failure,
            message: 'Ocurrio un error inesperado',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emite [cargando, fallo] con mensaje genérico cuando el login falla con DatabaseFailure',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => Result.err(DatabaseFailure()));
        },
        act: (cubit) => cubit.login(
          username: 'user',
          password: 'pass',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(
            status: LoginStatus.failure,
            message: 'Ocurrio un error inesperado',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'maneja usuario y contraseña vacíos',
        build: buildCubit,
        setUp: () {
          when(() => mockAuthRepository.login(
                    username: any(named: 'username'),
                    password: any(named: 'password'),
                  ))
              .thenAnswer((_) async => Result.err(
                  ResultFailure('Username and password are required')));
        },
        act: (cubit) => cubit.login(
          username: '',
          password: '',
        ),
        expect: () => [
          const LoginState(status: LoginStatus.loading),
          const LoginState(
            status: LoginStatus.failure,
            message: 'Username and password are required',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'conserva el mensaje de estado anterior cuando el nuevo login es exitoso',
        build: buildCubit,
        seed: () => const LoginState(
          status: LoginStatus.failure,
          message: 'Previous error',
        ),
        setUp: () {
          when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => const Result.ok(unit));
        },
        act: (cubit) => cubit.login(
          username: 'user',
          password: 'pass',
        ),
        expect: () => [
          const LoginState(
            status: LoginStatus.loading,
            message: 'Previous error',
          ),
          const LoginState(
            status: LoginStatus.success,
            message: 'Previous error',
          ),
        ],
      );
    });
  });
}
