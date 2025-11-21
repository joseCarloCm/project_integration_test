import 'package:bloc_test/bloc_test.dart';
import 'package:failures/failures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/cubit/article_cubit.dart';
import 'package:test_integration/features/models/article.dart';
import 'package:test_integration/features/repository/article_repository.dart';

// Mock del repositorio de artículos
class MockArticleRepository extends Mock implements ArticleRepository {}

void main() {
  late MockArticleRepository mockArticleRepository;

  // Artículo de prueba
  const testArticle = Article(
    barcode: '1234567890',
    alternateCode: 'ALT001',
    description: 'Artículo de prueba',
    shortName: 'Test',
    price: 100.0,
    isOpenPrice: false,
    priceIncludesIVA: true,
  );

  setUp(() {
    mockArticleRepository = MockArticleRepository();
  });

  group('ArticleCubit -', () {
    // Estado inicial
    test('el estado inicial es ArticleState con status initial', () {
      final cubit = ArticleCubit(articleRepository: mockArticleRepository);
      expect(cubit.state, equals(const ArticleState()));
      expect(cubit.state.status, equals(ArticleStatus.initial));
    });

    // Crear artículo exitoso
    blocTest<ArticleCubit, ArticleState>(
      'emite [creatingArticle, articleCreated] cuando createArticle es exitoso',
      build: () {
        // Configurar el mock para retornar éxito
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

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.createArticle(
        barcode: testArticle.barcode,
        alternateCode: testArticle.alternateCode,
        description: testArticle.description,
        shortName: testArticle.shortName,
        price: testArticle.price,
        isOpenPrice: testArticle.isOpenPrice,
        priceIncludesIVA: testArticle.priceIncludesIVA,
      ),
      expect: () => [
        const ArticleState(status: ArticleStatus.creatingArticle),
        const ArticleState(status: ArticleStatus.articleCreated),
      ],
      verify: (_) {
        // Verificar que se llamó al método con los parámetros correctos
        verify(
          () => mockArticleRepository.createArticle(
            barcode: testArticle.barcode,
            alternateCode: testArticle.alternateCode,
            description: testArticle.description,
            shortName: testArticle.shortName,
            price: testArticle.price,
            isOpenPrice: testArticle.isOpenPrice,
            priceIncludesIVA: testArticle.priceIncludesIVA,
          ),
        ).called(1);
      },
    );

    // Crear artículo con error de validación
    blocTest<ArticleCubit, ArticleState>(
      'emite [creatingArticle, error] cuando createArticle falla por validación',
      build: () {
        // Configurar el mock para retornar error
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
            ResultFailure('El código de barras es requerido'),
          ),
        );

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.createArticle(
        barcode: '',
        alternateCode: '',
        description: 'Test',
        shortName: 'T',
        price: 10.0,
        isOpenPrice: false,
        priceIncludesIVA: false,
      ),
      expect: () => [
        const ArticleState(status: ArticleStatus.creatingArticle),
        const ArticleState(
          status: ArticleStatus.error,
          errorMessage: 'El código de barras es requerido',
        ),
      ],
    );

    // Crear artículo con error de red
    blocTest<ArticleCubit, ArticleState>(
      'emite [creatingArticle, error] cuando createArticle falla por error de red',
      build: () {
        // Configurar el mock para retornar error de socket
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
        ).thenAnswer((_) async => Result.err(SocketFailure()));

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.createArticle(
        barcode: '123',
        alternateCode: '',
        description: 'Test',
        shortName: 'T',
        price: 10.0,
        isOpenPrice: false,
        priceIncludesIVA: false,
      ),
      expect: () => [
        const ArticleState(status: ArticleStatus.creatingArticle),
        const ArticleState(
          status: ArticleStatus.error,
          errorMessage: 'Error al crear el artículo',
        ),
      ],
    );

    // Cargar artículos exitoso
    blocTest<ArticleCubit, ArticleState>(
      'emite [loadingArticles, articlesLoaded] cuando loadArticles es exitoso',
      build: () {
        // Configurar el mock para retornar lista de artículos
        when(() => mockArticleRepository.getArticles()).thenAnswer(
          (_) async => const Result.ok([testArticle]),
        );

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.loadArticles(),
      expect: () => [
        const ArticleState(status: ArticleStatus.loadingArticles),
        const ArticleState(
          status: ArticleStatus.articlesLoaded,
          articles: [testArticle],
        ),
      ],
      verify: (_) {
        // Verificar que se llamó al método
        verify(() => mockArticleRepository.getArticles()).called(1);
      },
    );

    // Cargar artículos con lista vacía
    blocTest<ArticleCubit, ArticleState>(
      'emite [loadingArticles, articlesLoaded] con lista vacía cuando no hay artículos',
      build: () {
        // Configurar el mock para retornar lista vacía
        when(() => mockArticleRepository.getArticles()).thenAnswer(
          (_) async => const Result.ok([]),
        );

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.loadArticles(),
      expect: () => [
        const ArticleState(status: ArticleStatus.loadingArticles),
        const ArticleState(
          status: ArticleStatus.articlesLoaded,
          articles: [],
        ),
      ],
    );

    // Cargar artículos con error
    blocTest<ArticleCubit, ArticleState>(
      'emite [loadingArticles, error] cuando loadArticles falla',
      build: () {
        // Configurar el mock para retornar error
        when(() => mockArticleRepository.getArticles()).thenAnswer(
          (_) async => Result.err(RequestFailure()),
        );

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.loadArticles(),
      expect: () => [
        const ArticleState(status: ArticleStatus.loadingArticles),
        const ArticleState(
          status: ArticleStatus.error,
          errorMessage: 'Error al cargar los artículos',
        ),
      ],
    );

    // Reset del estado
    blocTest<ArticleCubit, ArticleState>(
      'emite estado inicial cuando se llama reset',
      build: () => ArticleCubit(articleRepository: mockArticleRepository),
      seed: () => const ArticleState(
        status: ArticleStatus.error,
        errorMessage: 'Error de prueba',
      ),
      act: (cubit) => cubit.reset(),
      expect: () => [const ArticleState()],
    );

    // Múltiples artículos
    blocTest<ArticleCubit, ArticleState>(
      'emite lista con múltiples artículos cuando loadArticles retorna varios',
      build: () {
        const article2 = Article(
          barcode: '0987654321',
          alternateCode: 'ALT002',
          description: 'Segundo artículo',
          shortName: 'Test2',
          price: 200.0,
          isOpenPrice: true,
          priceIncludesIVA: false,
        );

        // Configurar el mock para retornar múltiples artículos
        when(() => mockArticleRepository.getArticles()).thenAnswer(
          (_) async => const Result.ok([testArticle, article2]),
        );

        return ArticleCubit(articleRepository: mockArticleRepository);
      },
      act: (cubit) => cubit.loadArticles(),
      expect: () => [
        const ArticleState(status: ArticleStatus.loadingArticles),
        const ArticleState(
          status: ArticleStatus.articlesLoaded,
          articles: [
            testArticle,
            Article(
              barcode: '0987654321',
              alternateCode: 'ALT002',
              description: 'Segundo artículo',
              shortName: 'Test2',
              price: 200.0,
              isOpenPrice: true,
              priceIncludesIVA: false,
            ),
          ],
        ),
      ],
    );
  });
}
