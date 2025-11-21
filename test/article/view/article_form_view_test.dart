import 'package:failures/failures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/presentation/article_form_view.dart';
import 'package:test_integration/features/repository/article_repository.dart';
import 'package:test_integration/injector.dart';

// Mock del repositorio de artículos
class MockArticleRepository extends Mock implements ArticleRepository {}

void main() {
  late MockArticleRepository mockArticleRepository;

  setUpAll(() async {
    // Inicializar GetIt
    await initializeDependencies();
  });

  setUp(() {
    mockArticleRepository = MockArticleRepository();
    // Reemplazar el repositorio real con el mock
    sl.allowReassignment = true;
    sl.registerSingleton<ArticleRepository>(mockArticleRepository);
  });

  tearDown(() {
    // Resetear el mock después de cada test
    reset(mockArticleRepository);
  });

  // Función helper para crear el widget bajo prueba
  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: const ArticleFormView(),
      routes: {
        '/articles': (context) =>
            const Scaffold(body: Center(child: Text('Articles'))),
      },
    );
  }

  group('ArticleFormView -', () {
    // Verificar que todos los campos se renderizan
    testWidgets('renderiza todos los campos del formulario correctamente',
        (tester) async {
      // Arrange - Preparar el mock
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer((_) async => const Result.ok(unit));

      // Act - Construir el widget
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert - Verificar que todos los campos están presentes
      expect(find.text('Crear Artículo'), findsOneWidget);
      expect(find.byKey(const ValueKey('barcode_field')), findsOneWidget);
      expect(
          find.byKey(const ValueKey('alternate_code_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('description_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('short_name_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('price_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('open_price_checkbox')), findsOneWidget);
      expect(
          find.byKey(const ValueKey('includes_iva_checkbox')), findsOneWidget);
      expect(find.byKey(const ValueKey('create_button')), findsOneWidget);
    });

    // Validación de campos requeridos
    testWidgets(
        'muestra errores de validación cuando se envía formulario vacío',
        (tester) async {
      // Arrange
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer((_) async => const Result.ok(unit));

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Intentar enviar formulario sin llenar campos
      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pump();

      // Assert - Verificar mensajes de error
      expect(find.text('El código de barras es requerido'), findsOneWidget);
      expect(find.text('La descripción es requerida'), findsOneWidget);
      expect(find.text('El precio es requerido'), findsOneWidget);
    });

    // Crear artículo exitoso
    testWidgets(
        'crea un artículo exitosamente cuando todos los campos son válidos',
        (tester) async {
      // Arrange - Configurar el mock para retornar éxito
      when(
        () => mockArticleRepository.createArticle(
          barcode: '1234567890',
          alternateCode: 'ALT001',
          description: 'Artículo de prueba',
          shortName: 'Test',
          price: 100.0,
          isOpenPrice: true,
          priceIncludesIVA: true,
        ),
      ).thenAnswer((_) async => const Result.ok(unit));

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Llenar el formulario
      await tester.enterText(
          find.byKey(const ValueKey('barcode_field')), '1234567890');
      await tester.enterText(
          find.byKey(const ValueKey('alternate_code_field')), 'ALT001');
      await tester.enterText(find.byKey(const ValueKey('description_field')),
          'Artículo de prueba');
      await tester.enterText(
          find.byKey(const ValueKey('short_name_field')), 'Test');
      await tester.enterText(
          find.byKey(const ValueKey('price_field')), '100.0');

      // Marcar los checkboxes
      await tester.tap(find.byKey(const ValueKey('open_price_checkbox')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('includes_iva_checkbox')));
      await tester.pump();

      // Enviar el formulario
      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pump();

      // Esperar a que se complete la operación
      await tester.pumpAndSettle();

      // Assert - Verificar que se muestra el mensaje de éxito
      expect(find.text('Artículo creado exitosamente'), findsOneWidget);

      // Verificar que se llamó al repositorio con los parámetros correctos
      verify(
        () => mockArticleRepository.createArticle(
          barcode: '1234567890',
          alternateCode: 'ALT001',
          description: 'Artículo de prueba',
          shortName: 'Test',
          price: 100.0,
          isOpenPrice: true,
          priceIncludesIVA: true,
        ),
      ).called(1);
    });

    // Error al crear artículo
    testWidgets(
        'muestra mensaje de error cuando falla la creación del artículo',
        (tester) async {
      // Arrange - Configurar el mock para retornar error
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer(
        (_) async => Result.err(
          ResultFailure('Ya existe un artículo con ese código de barras'),
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Llenar y enviar el formulario
      await tester.enterText(
          find.byKey(const ValueKey('barcode_field')), '1234567890');
      await tester.enterText(
          find.byKey(const ValueKey('description_field')), 'Test');
      await tester.enterText(find.byKey(const ValueKey('price_field')), '10.0');

      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pump();
      await tester.pumpAndSettle();

      // Assert - Verificar que se muestra el mensaje de error
      expect(
        find.text('Ya existe un artículo con ese código de barras'),
        findsOneWidget,
      );
    });

    // Indicador de carga durante la creación
    testWidgets('muestra indicador de carga mientras se crea el artículo',
        (tester) async {
      // Arrange - Configurar el mock con delay
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer(
        (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return const Result.ok(unit);
        },
      );

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Llenar y enviar el formulario
      await tester.enterText(
          find.byKey(const ValueKey('barcode_field')), '123');
      await tester.enterText(
          find.byKey(const ValueKey('description_field')), 'Test');
      await tester.enterText(find.byKey(const ValueKey('price_field')), '10.0');

      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pump();

      // Assert - Verificar que se muestra el indicador de carga
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Limpiar timers pendientes
      await tester.pumpAndSettle();
    });

    // Limpiar formulario después de crear
    testWidgets('limpia el formulario después de crear exitosamente',
        (tester) async {
      // Arrange
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer((_) async => const Result.ok(unit));

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Llenar y enviar el formulario
      await tester.enterText(
          find.byKey(const ValueKey('barcode_field')), '123');
      await tester.enterText(
          find.byKey(const ValueKey('description_field')), 'Test');
      await tester.enterText(find.byKey(const ValueKey('price_field')), '10.0');
      await tester.tap(find.byKey(const ValueKey('open_price_checkbox')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pumpAndSettle();

      // Assert - Verificar que los campos están vacíos
      final barcodeField = tester
          .widget<TextFormField>(find.byKey(const ValueKey('barcode_field')));
      final descriptionField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('description_field')));
      final priceField = tester
          .widget<TextFormField>(find.byKey(const ValueKey('price_field')));

      expect(barcodeField.controller?.text, isEmpty);
      expect(descriptionField.controller?.text, isEmpty);
      expect(priceField.controller?.text, isEmpty);

      // Verificar que los checkboxes están desmarcados
      final openPriceCheckbox = tester.widget<CheckboxListTile>(
          find.byKey(const ValueKey('open_price_checkbox')));
      expect(openPriceCheckbox.value, false);
    });

    // Validación de precio negativo
    testWidgets('no permite crear artículo con precio negativo',
        (tester) async {
      // Arrange
      when(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      ).thenAnswer((_) async => const Result.ok(unit));

      await tester.pumpWidget(createWidgetUnderTest());

      // Act - Intentar ingresar precio negativo
      await tester.enterText(
          find.byKey(const ValueKey('barcode_field')), '123');
      await tester.enterText(
          find.byKey(const ValueKey('description_field')), 'Test');
      await tester.enterText(find.byKey(const ValueKey('price_field')), '-10');

      await tester.tap(find.byKey(const ValueKey('create_button')));
      await tester.pump();

      // Assert - Verificar mensaje de error (el campo precio está vacío porque el filtro no permite -)
      expect(find.text('El precio es requerido'), findsOneWidget);

      // Verificar que NO se llamó al repositorio
      verifyNever(
        () => mockArticleRepository.createArticle(
          barcode: any(named: 'barcode'),
          alternateCode: any(named: 'alternateCode'),
          description: any(named: 'description'),
          shortName: any(named: 'shortName'),
          price: any(named: 'price'),
          isOpenPrice: any(named: 'isOpenPrice'),
          priceIncludesIVA: any(named: 'priceIncludesIVA'),
        ),
      );
    });
  });
}
