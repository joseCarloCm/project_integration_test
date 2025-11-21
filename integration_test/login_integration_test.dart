import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:test_integration/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Tests de Integración de Login', () {
    testWidgets('debe mostrar la pantalla de login correctamente',
        (tester) async {
      // Preparar y Actuar - Iniciar la aplicación
      app.main();
      await tester.pumpAndSettle();

      // Verificar que se muestra la pantalla de login
      expect(find.byKey(const ValueKey('usernameField')), findsOneWidget);
      expect(find.byKey(const ValueKey('passwordField')), findsOneWidget);
      expect(find.byKey(const ValueKey('loginButton')), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsWidgets);
    });

    testWidgets('debe completar el flujo de login con credenciales correctas',
        (tester) async {
      // Preparar - Iniciar la aplicación
      app.main();
      await tester.pumpAndSettle();

      // Actuar - Ingresar credenciales correctas
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'user');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), '123456');

      // Hacer tap en el botón de login
      await tester.tap(find.byKey(const ValueKey('loginButton')));

      // Verificar que aparece el indicador de carga (opcional)
      await tester.pump();
      // El indicador de carga puede aparecer y desaparecer muy rápido

      // Esperar a que complete el proceso y navegue
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verificar que el proceso completó (no hay indicador de carga)
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Verificar que navegó a la pantalla de artículos
      expect(find.text('Gestión de Artículos'), findsOneWidget);
      expect(find.text('Crear Artículo'), findsWidgets);

      // Los campos de login ya no deben existir (navegó a otra pantalla)
      expect(find.byKey(const ValueKey('usernameField')), findsNothing);
      expect(find.byKey(const ValueKey('passwordField')), findsNothing);
      expect(find.byKey(const ValueKey('loginButton')), findsNothing);
    });

    testWidgets('debe manejar credenciales incorrectas', (tester) async {
      // Preparar - Iniciar la aplicación
      app.main();
      await tester.pumpAndSettle();

      // Actuar - Ingresar credenciales incorrectas
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'wrong');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), 'wrong');

      // Hacer tap en el botón de login
      await tester.tap(find.byKey(const ValueKey('loginButton')));

      // Esperar a que complete el proceso
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verificar que el proceso completó (no hay indicador de carga)
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Los campos deben seguir existiendo (no navegó porque las credenciales son incorrectas)
      expect(find.byKey(const ValueKey('usernameField')), findsOneWidget);
      expect(find.byKey(const ValueKey('passwordField')), findsOneWidget);
      expect(find.byKey(const ValueKey('loginButton')), findsOneWidget);

      // No debe estar en la pantalla de artículos
      expect(find.text('Gestión de Artículos'), findsNothing);
    });

    testWidgets('debe permitir interacción continua con los campos',
        (tester) async {
      // Preparar - Iniciar la aplicación
      app.main();
      await tester.pumpAndSettle();

      // Actuar - Probar múltiples interacciones

      // Primera entrada
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'test');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), 'test');

      // Limpiar campos
      await tester.enterText(find.byKey(const ValueKey('usernameField')), '');
      await tester.enterText(find.byKey(const ValueKey('passwordField')), '');

      // Segunda entrada
      await tester.enterText(
          find.byKey(const ValueKey('usernameField')), 'user');
      await tester.enterText(
          find.byKey(const ValueKey('passwordField')), '123456');

      // Verificar que los campos están funcionando
      expect(find.byKey(const ValueKey('usernameField')), findsOneWidget);
      expect(find.byKey(const ValueKey('passwordField')), findsOneWidget);
      expect(find.byKey(const ValueKey('loginButton')), findsOneWidget);

      // Hacer login exitoso
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verificar que completó y navegó a la pantalla de artículos
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Gestión de Artículos'), findsOneWidget);

      // Los campos de login ya no deben existir
      expect(find.byKey(const ValueKey('usernameField')), findsNothing);
      expect(find.byKey(const ValueKey('passwordField')), findsNothing);
      expect(find.byKey(const ValueKey('loginButton')), findsNothing);
    });
  });
}
