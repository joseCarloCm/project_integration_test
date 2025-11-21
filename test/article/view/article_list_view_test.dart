import 'package:failures/failures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/models/article.dart';
import 'package:test_integration/features/presentation/article_list_view.dart';
import 'package:test_integration/features/repository/article_repository.dart';
import 'package:test_integration/injector.dart';

// Mock del repositorio de artículos
class MockArticleRepository extends Mock implements ArticleRepository {}

void main() {
  late MockArticleRepository mockArticleRepository;

  // Artículos de prueba
  const testArticle1 = Article(
    barcode: '1234567890',
    alternateCode: 'ALT001',
    description: 'Artículo de prueba 1',
    shortName: 'Test1',
    price: 100.0,
    isOpenPrice: false,
    priceIncludesIVA: true,
  );

  const testArticle2 = Article(
    barcode: '0987654321',
    alternateCode: 'ALT002',
    description: 'Artículo de prueba 2',
    shortName: 'Test2',
    price: 200.0,
    isOpenPrice: true,
    priceIncludesIVA: false,
  );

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
    return const MaterialApp(
      home: ArticleListView(),
    );
  }

  group('ArticleListView -', () {
    // Renderiza correctamente
    testWidgets('renderiza la vista de lista correctamente', (tester) async {
      // Arrange - Configurar el mock para retornar lista vacía
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(const ValueKey('refresh_button')), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    // Muestra indicador de carga
    testWidgets('muestra indicador de carga mientras se cargan los artículos',
        (tester) async {
      // Arrange - Configurar el mock con delay
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return const Result.ok([]);
        },
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      // Assert - Verificar que se muestra el indicador de carga
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Limpiar timers pendientes
      await tester.pumpAndSettle();
    });

    // Lista vacía
    testWidgets('muestra mensaje cuando no hay artículos', (tester) async {
      // Arrange
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('No hay artículos registrados'), findsOneWidget);
      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    });

    // Lista con artículos
    testWidgets('muestra lista de artículos correctamente', (tester) async {
      // Arrange
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1, testArticle2]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Verificar que se muestran ambos artículos
      expect(find.byKey(const ValueKey('articles_list')), findsOneWidget);
      expect(
        find.byKey(ValueKey('article_item_${testArticle1.barcode}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('article_item_${testArticle2.barcode}')),
        findsOneWidget,
      );

      // Verificar que se muestran los datos de los artículos
      expect(find.text(testArticle1.description), findsOneWidget);
      expect(find.text(testArticle2.description), findsOneWidget);
      expect(find.text('\$${testArticle1.price.toStringAsFixed(2)}'),
          findsOneWidget);
      expect(find.text('\$${testArticle2.price.toStringAsFixed(2)}'),
          findsOneWidget);
    });

    // Manejo de errores
    testWidgets('muestra mensaje de error cuando falla la carga',
        (tester) async {
      // Arrange
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => Result.err(
          ResultFailure('Error al cargar los artículos'),
        ),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Error al cargar los artículos'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    // Botón de reintentar
    testWidgets('reintenta la carga cuando se presiona el botón',
        (tester) async {
      // Arrange - Primera llamada retorna error
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => Result.err(RequestFailure()),
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Verificar que se muestra el error
      expect(find.text('Reintentar'), findsOneWidget);

      // Configurar el mock para la segunda llamada
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1]),
      );

      // Act - Presionar el botón de reintentar
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      // Assert - Verificar que ahora se muestra el artículo
      expect(find.text(testArticle1.description), findsOneWidget);

      // Verificar que se llamó al repositorio 2 veces
      verify(() => mockArticleRepository.getArticles()).called(2);
    });

    // Botón de refrescar
    testWidgets('recarga la lista cuando se presiona el botón de refrescar',
        (tester) async {
      // Arrange - Primera llamada
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1]),
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Verificar estado inicial
      expect(find.text(testArticle1.description), findsOneWidget);

      // Configurar mock para segunda llamada
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1, testArticle2]),
      );

      // Act - Presionar el botón de refrescar
      await tester.tap(find.byKey(const ValueKey('refresh_button')));
      await tester.pumpAndSettle();

      // Assert - Verificar que ahora se muestran ambos artículos
      expect(find.text(testArticle1.description), findsOneWidget);
      expect(find.text(testArticle2.description), findsOneWidget);

      // Verificar que se llamó al repositorio 2 veces
      verify(() => mockArticleRepository.getArticles()).called(2);
    });

    // Badges de precio abierto e IVA
    testWidgets('muestra badges de "Precio Abierto" e "Incluye IVA"',
        (tester) async {
      // Arrange
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1, testArticle2]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Verificar badges
      // testArticle1 tiene priceIncludesIVA = true
      expect(find.text('Incluye IVA'), findsOneWidget);
      // testArticle2 tiene isOpenPrice = true
      expect(find.text('Precio Abierto'), findsOneWidget);
    });

    // Información completa del artículo
    testWidgets('muestra toda la información del artículo en el card',
        (tester) async {
      // Arrange
      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([testArticle1]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Verificar que se muestra toda la información
      expect(find.text(testArticle1.description), findsOneWidget);
      expect(find.text('Código: ${testArticle1.barcode}'), findsOneWidget);
      expect(
          find.text('Nombre corto: ${testArticle1.shortName}'), findsOneWidget);
      expect(
        find.text('Código alterno: ${testArticle1.alternateCode}'),
        findsOneWidget,
      );
      expect(
        find.text('\$${testArticle1.price.toStringAsFixed(2)}'),
        findsOneWidget,
      );
    });

    // Avatar con inicial
    testWidgets('muestra avatar con la inicial del nombre corto o descripción',
        (tester) async {
      // Arrange - Artículo con nombre corto
      const articleWithShortName = Article(
        barcode: '111',
        alternateCode: '',
        description: 'Producto ABC',
        shortName: 'Test',
        price: 50.0,
        isOpenPrice: false,
        priceIncludesIVA: false,
      );

      // Artículo sin nombre corto
      const articleWithoutShortName = Article(
        barcode: '222',
        alternateCode: '',
        description: 'Producto XYZ',
        shortName: '',
        price: 75.0,
        isOpenPrice: false,
        priceIncludesIVA: false,
      );

      when(() => mockArticleRepository.getArticles()).thenAnswer(
        (_) async => const Result.ok([
          articleWithShortName,
          articleWithoutShortName,
        ]),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Verificar que se muestran los CircleAvatar
      expect(find.byType(CircleAvatar), findsNWidgets(2));
      // Verificar que se usa la inicial del shortName 'T'
      expect(find.text('T'), findsOneWidget);
      // Verificar que se usa la inicial de la descripción 'P'
      expect(find.text('P'), findsOneWidget);
    });
  });
}
