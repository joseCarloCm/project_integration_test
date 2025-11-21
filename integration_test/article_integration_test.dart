import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:test_integration/features/api/article_api.dart';
import 'package:test_integration/injector.dart';
import 'package:test_integration/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Article Integration Tests -', () {
    setUp(() async {
      // Inicializar dependencias
      await initializeDependencies();
      // Limpiar artículos previos
      final articleApi = ArticleApi();
      articleApi.clear();
    });

    testWidgets('flujo completo: login y crear artículo', (tester) async {
      // Arrange - Iniciar la aplicación
      app.main();
      await tester.pumpAndSettle();

      // Verificar que estamos en la pantalla de login
      expect(find.byKey(const ValueKey('usernameField')), findsOneWidget);
      expect(find.byKey(const ValueKey('passwordField')), findsOneWidget);

      // Act - Realizar login
      await tester.enterText(
        find.byKey(const ValueKey('usernameField')),
        'user',
      );
      await tester.enterText(
        find.byKey(const ValueKey('passwordField')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verificar que navegó a la pantalla de artículos
      expect(find.text('Gestión de Artículos'), findsOneWidget);
      expect(find.text('Crear Artículo'), findsWidgets);

      // Llenar el formulario de artículo
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '1234567890',
      );
      await tester.enterText(
        find.byKey(const ValueKey('alternate_code_field')),
        'ALT001',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Artículo de integración',
      );
      await tester.enterText(
        find.byKey(const ValueKey('short_name_field')),
        'IntTest',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '150.50',
      );
      await tester.pump();

      // Hacer scroll para ver los checkboxes y el botón
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('includes_iva_checkbox')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();

      // Marcar checkboxes
      final ivaCheckbox = find.byKey(const ValueKey('includes_iva_checkbox'));
      await tester.ensureVisible(ivaCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(ivaCheckbox);
      await tester.pumpAndSettle();

      // Hacer scroll hasta el botón
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();

      // Enviar formulario - tap en el centro del botón
      final createButton = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      await tester.tap(createButton);
      await tester.pump(); // Start the gesture
      await tester
          .pump(const Duration(milliseconds: 100)); // Wait for tap to register
      await tester.pumpAndSettle(
          const Duration(seconds: 3)); // Wait for async operations

      // Assert - Verificar mensaje de éxito
      expect(find.text('Artículo creado exitosamente'), findsOneWidget);

      // Navegar a la lista de artículos usando las tabs
      final listTab = find.text('Lista de Artículos');
      await tester.ensureVisible(listTab);
      await tester.pumpAndSettle();
      await tester.tap(listTab);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verificar que el artículo aparece en la lista
      expect(find.text('Artículo de integración'), findsOneWidget);
      expect(find.text('\$150.50'), findsOneWidget);
      expect(find.text('Incluye IVA'), findsOneWidget);
    });

    testWidgets('no permite crear artículo con código de barras duplicado',
        (tester) async {
      // Arrange - Iniciar la aplicación y hacer login
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(
        find.byKey(const ValueKey('usernameField')),
        'user',
      );
      await tester.enterText(
        find.byKey(const ValueKey('passwordField')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Crear primer artículo
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '1111111111',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Primer artículo',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '100.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final createButton1 = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(createButton1);
      await tester.pumpAndSettle();
      await tester.tap(createButton1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verificar primer artículo creado
      expect(find.text('Artículo creado exitosamente'), findsOneWidget);

      // Esperar a que desaparezca el snackbar
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Intentar crear segundo artículo con mismo código de barras
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '1111111111',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Segundo artículo',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '200.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final createButton2 = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(createButton2);
      await tester.pumpAndSettle();
      await tester.tap(createButton2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Assert - Verificar mensaje de error
      expect(
        find.text('Ya existe un artículo con ese código de barras'),
        findsOneWidget,
      );
    });

    testWidgets('valida campos requeridos al crear artículo', (tester) async {
      // Arrange - Iniciar la aplicación y hacer login
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(
        find.byKey(const ValueKey('usernameField')),
        'user',
      );
      await tester.enterText(
        find.byKey(const ValueKey('passwordField')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Intentar enviar formulario vacío
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final createButtonEmpty = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(createButtonEmpty);
      await tester.pumpAndSettle();
      await tester.tap(createButtonEmpty);
      await tester.pump();

      // Assert - Verificar mensajes de validación
      expect(find.text('El código de barras es requerido'), findsOneWidget);
      expect(find.text('La descripción es requerida'), findsOneWidget);
      expect(find.text('El precio es requerido'), findsOneWidget);
    });

    testWidgets('crea múltiples artículos y verifica la lista', (tester) async {
      // Arrange - Iniciar la aplicación y hacer login
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(
        find.byKey(const ValueKey('usernameField')),
        'user',
      );
      await tester.enterText(
        find.byKey(const ValueKey('passwordField')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Crear primer artículo
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '1111111111',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Artículo Uno',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '100.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final btn1 = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(btn1);
      await tester.pumpAndSettle();
      await tester.tap(btn1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Crear segundo artículo
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '2222222222',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Artículo Dos',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '200.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final btn2 = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(btn2);
      await tester.pumpAndSettle();
      await tester.tap(btn2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Crear tercer artículo
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '3333333333',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Artículo Tres',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '300.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final btn3 = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(btn3);
      await tester.pumpAndSettle();
      await tester.tap(btn3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Assert - Verificar que el último artículo se creó exitosamente
      expect(find.text('Artículo creado exitosamente'), findsOneWidget);

      // Navegar a la lista y verificar que hay 3 artículos
      final listTab2 = find.text('Lista de Artículos');
      await tester.ensureVisible(listTab2);
      await tester.pumpAndSettle();
      await tester.tap(listTab2);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verificar que se muestran los 3 artículos
      expect(find.text('Artículo Uno'), findsOneWidget);
      expect(find.text('Artículo Dos'), findsOneWidget);
      expect(find.text('Artículo Tres'), findsOneWidget);
    });

    testWidgets('verifica que los checkboxes funcionan correctamente',
        (tester) async {
      // Arrange - Iniciar la aplicación y hacer login
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(
        find.byKey(const ValueKey('usernameField')),
        'user',
      );
      await tester.enterText(
        find.byKey(const ValueKey('passwordField')),
        '123456',
      );
      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Marcar checkbox de precio abierto
      await tester.tap(find.byKey(const ValueKey('open_price_checkbox')));
      await tester.pump();

      // Verificar que el checkbox está marcado
      final openPriceCheckbox = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey('open_price_checkbox')),
      );
      expect(openPriceCheckbox.value, true);

      // Marcar checkbox de IVA
      await tester.tap(find.byKey(const ValueKey('includes_iva_checkbox')));
      await tester.pump();

      // Verificar que el checkbox está marcado
      final ivaCheckbox = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey('includes_iva_checkbox')),
      );
      expect(ivaCheckbox.value, true);

      // Crear artículo con ambos checkboxes marcados
      await tester.enterText(
        find.byKey(const ValueKey('barcode_field')),
        '9999999999',
      );
      await tester.enterText(
        find.byKey(const ValueKey('description_field')),
        'Artículo con checks',
      );
      await tester.enterText(
        find.byKey(const ValueKey('price_field')),
        '500.0',
      );

      await tester.dragUntilVisible(
        find.byKey(const ValueKey('create_button')),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      await tester.pumpAndSettle();
      final btnCheckbox = find.byKey(const ValueKey('create_button'));
      await tester.ensureVisible(btnCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(btnCheckbox);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Assert - Verificar creación exitosa
      expect(find.text('Artículo creado exitosamente'), findsOneWidget);
    });
  });
}
