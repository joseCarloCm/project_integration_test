import 'package:bloc_test/bloc_test.dart';
import 'package:failures/failures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/presentation/cubit/login_cubit.dart';
import 'package:test_integration/features/presentation/widgets/login_body.dart';
import 'package:test_integration/features/repository/auth_repository.dart';

// Clases Mock
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('Tests de Widget LoginView', () {
    late MockAuthRepository mockAuthRepository;
    late LoginCubit loginCubit;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      loginCubit = LoginCubit(authRepository: mockAuthRepository);
    });

    tearDown(() {
      loginCubit.close();
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: Scaffold(
          body: BlocProvider<LoginCubit>.value(
            value: loginCubit,
            child: const LoginBody(),
          ),
        ),
        routes: {
          '/articles': (context) =>
              const Scaffold(body: Center(child: Text('Articles'))),
        },
      );
    }

    testWidgets('debe renderizar el formulario de login correctamente',
        (tester) async {
      // Actuar
      await tester.pumpWidget(createWidgetUnderTest());

      // Verificar
      expect(find.byKey(const ValueKey('usernameField')), findsOneWidget);
      expect(find.byKey(const ValueKey('passwordField')), findsOneWidget);
      expect(find.byKey(const ValueKey('loginButton')), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('debe mostrar indicador de carga durante el login',
        (tester) async {
      // Preparar - Agregar un retraso para simular operación asíncrona
      when(() => mockAuthRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return const Result.ok(unit);
      });

      await tester.pumpWidget(createWidgetUnderTest());

      // Actuar
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'user');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), '123456');

      // Activar login pero no esperar a que complete aún
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pump(); // Esto mostrará el estado de carga

      // Verificar - El indicador de carga debe ser visible
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Ahora esperar a que complete
      await tester.pumpAndSettle();

      // Verificar - El indicador de carga debe desaparecer después de completarse
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('debe llamar al repositorio de login en login exitoso',
        (tester) async {
      // Preparar
      when(() => mockAuthRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => const Result.ok(unit));

      await tester.pumpWidget(createWidgetUnderTest());

      // Actuar
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'user');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), '123456');
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle();

      // Verificar - Verificar que se llamó al repositorio
      verify(() => mockAuthRepository.login(
            username: 'user',
            password: '123456',
          )).called(1);

      // Verificar - El indicador de carga debe desaparecer después del éxito
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('debe llamar al repositorio de login en login fallido',
        (tester) async {
      // Preparar
      when(() => mockAuthRepository.login(
                username: any(named: 'username'),
                password: any(named: 'password'),
              ))
          .thenAnswer(
              (_) async => Result.err(ResultFailure('Invalid credentials')));

      await tester.pumpWidget(createWidgetUnderTest());

      // Actuar
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'wrong');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), 'wrong');
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle();

      // Verificar - Verificar que se llamó al repositorio
      verify(() => mockAuthRepository.login(
            username: 'wrong',
            password: 'wrong',
          )).called(1);

      // Verificar - El indicador de carga debe desaparecer después del error
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('debe manejar errores inesperados', (tester) async {
      // Preparar
      when(() => mockAuthRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => Result.err(SocketFailure()));

      await tester.pumpWidget(createWidgetUnderTest());

      // Actuar
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'user');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), '123456');
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle();

      // Verificar - Verificar que se llamó al repositorio
      verify(() => mockAuthRepository.login(
            username: 'user',
            password: '123456',
          )).called(1);

      // Verificar - El indicador de carga debe desaparecer después del error
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('LoginCubit', () {
    late MockAuthRepository mockAuthRepository;
    late LoginCubit loginCubit;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      loginCubit = LoginCubit(authRepository: mockAuthRepository);
    });

    tearDown(() {
      loginCubit.close();
    });

    blocTest<LoginCubit, LoginState>(
      'debe emitir [cargando, éxito] cuando el login es exitoso',
      build: () {
        when(() => mockAuthRepository.login(
              username: any(named: 'username'),
              password: any(named: 'password'),
            )).thenAnswer((_) async => const Result.ok(unit));
        return loginCubit;
      },
      act: (cubit) => cubit.login(username: 'user', password: '123456'),
      expect: () => [
        const LoginState(status: LoginStatus.loading),
        const LoginState(status: LoginStatus.success),
      ],
      verify: (_) {
        verify(() => mockAuthRepository.login(
              username: 'user',
              password: '123456',
            )).called(1);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'debe emitir [cargando, fallo] cuando el login falla con ResultFailure',
      build: () {
        when(() => mockAuthRepository.login(
                  username: any(named: 'username'),
                  password: any(named: 'password'),
                ))
            .thenAnswer(
                (_) async => Result.err(ResultFailure('Invalid credentials')));
        return loginCubit;
      },
      act: (cubit) => cubit.login(username: 'wrong', password: 'wrong'),
      expect: () => [
        const LoginState(status: LoginStatus.loading),
        const LoginState(
          status: LoginStatus.failure,
          message: 'Invalid credentials',
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'debe emitir [cargando, fallo] con mensaje genérico para otros fallos',
      build: () {
        when(() => mockAuthRepository.login(
              username: any(named: 'username'),
              password: any(named: 'password'),
            )).thenAnswer((_) async => Result.err(SocketFailure()));
        return loginCubit;
      },
      act: (cubit) => cubit.login(username: 'user', password: '123456'),
      expect: () => [
        const LoginState(status: LoginStatus.loading),
        const LoginState(
          status: LoginStatus.failure,
          message: 'Ocurrio un error inesperado',
        ),
      ],
    );
  });
}
