import 'package:equatable/equatable.dart';
import 'package:failures/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/models/article.dart';
import 'package:test_integration/features/repository/article_repository.dart';

part 'article_state.dart';

class ArticleCubit extends Cubit<ArticleState> {
  ArticleCubit({
    required ArticleRepository articleRepository,
  })  : _articleRepository = articleRepository,
        super(const ArticleState());

  final ArticleRepository _articleRepository;

  /// Crea un nuevo artículo
  Future<void> createArticle({
    required String barcode,
    required String alternateCode,
    required String description,
    required String shortName,
    required double price,
    required bool isOpenPrice,
    required bool priceIncludesIVA,
  }) async {
    emit(state.copyWith(status: ArticleStatus.creatingArticle));

    final result = await _articleRepository.createArticle(
      barcode: barcode,
      alternateCode: alternateCode,
      description: description,
      shortName: shortName,
      price: price,
      isOpenPrice: isOpenPrice,
      priceIncludesIVA: priceIncludesIVA,
    );

    result.when(
      ok: (_) {
        emit(state.copyWith(status: ArticleStatus.articleCreated));
      },
      err: (failure) {
        final message = failure is ResultFailure
            ? failure.message
            : 'Error al crear el artículo';
        emit(
          state.copyWith(
            status: ArticleStatus.error,
            errorMessage: message,
          ),
        );
      },
    );
  }

  /// Obtiene la lista de artículos
  Future<void> loadArticles() async {
    emit(state.copyWith(status: ArticleStatus.loadingArticles));

    final result = await _articleRepository.getArticles();

    result.when(
      ok: (articles) {
        emit(
          state.copyWith(
            status: ArticleStatus.articlesLoaded,
            articles: articles,
          ),
        );
      },
      err: (failure) {
        final message = failure is ResultFailure
            ? failure.message
            : 'Error al cargar los artículos';
        emit(
          state.copyWith(
            status: ArticleStatus.error,
            errorMessage: message,
          ),
        );
      },
    );
  }

  /// Resetea el estado
  void reset() {
    emit(const ArticleState());
  }
}
