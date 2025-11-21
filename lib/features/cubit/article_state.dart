part of 'article_cubit.dart';

enum ArticleStatus {
  initial,
  creatingArticle,
  articleCreated,
  loadingArticles,
  articlesLoaded,
  error,
}

class ArticleState extends Equatable {
  const ArticleState({
    this.status = ArticleStatus.initial,
    this.articles = const [],
    this.errorMessage = '',
  });

  final ArticleStatus status;
  final List<Article> articles;
  final String errorMessage;

  @override
  List<Object?> get props => [status, articles, errorMessage];

  ArticleState copyWith({
    ArticleStatus? status,
    List<Article>? articles,
    String? errorMessage,
  }) {
    return ArticleState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
