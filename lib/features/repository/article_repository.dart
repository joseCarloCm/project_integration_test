import 'dart:io';

import 'package:failures/failures.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/api/article_api.dart';
import 'package:test_integration/features/models/article.dart';

class ArticleRepository {
  ArticleRepository({
    ArticleApi? articleApi,
  }) : _articleApi = articleApi ?? ArticleApi();

  final ArticleApi _articleApi;

  Future<Result<Unit, Failure>> createArticle({
    required String barcode,
    required String alternateCode,
    required String description,
    required String shortName,
    required double price,
    required bool isOpenPrice,
    required bool priceIncludesIVA,
  }) async {
    try {
      await _articleApi.createArticle(
        barcode: barcode,
        alternateCode: alternateCode,
        description: description,
        shortName: shortName,
        price: price,
        isOpenPrice: isOpenPrice,
        priceIncludesIVA: priceIncludesIVA,
      );
      return const Result.ok(unit);
    } on RequestException {
      return Result.err(RequestFailure());
    } on SocketException {
      return Result.err(SocketFailure());
    } on DatabaseException {
      return Result.err(DatabaseFailure());
    } on ResultException catch (e) {
      return Result.err(ResultFailure(e.message));
    }
  }

  Future<Result<List<Article>, Failure>> getArticles() async {
    try {
      final articles = await _articleApi.getArticles();
      return Result.ok(articles);
    } on RequestException {
      return Result.err(RequestFailure());
    } on SocketException {
      return Result.err(SocketFailure());
    } on DatabaseException {
      return Result.err(DatabaseFailure());
    } on ResultException catch (e) {
      return Result.err(ResultFailure(e.message));
    }
  }
}
