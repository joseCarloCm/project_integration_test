import 'package:failures/failures.dart';
import 'package:test_integration/features/models/article.dart';

class ArticleApi {
  // Almacenamiento en memoria para los artículos
  final List<Article> _articles = [];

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
    // Simular delay de red
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Validaciones
    if (barcode.isEmpty) {
      throw const ResultException('El código de barras es requerido');
    }

    if (description.isEmpty) {
      throw const ResultException('La descripción es requerida');
    }

    if (price < 0) {
      throw const ResultException('El precio debe ser mayor o igual a cero');
    }

    // Verificar si el código de barras ya existe
    if (_articles.any((article) => article.barcode == barcode)) {
      throw const ResultException('Ya existe un artículo con ese código de barras');
    }

    // Crear y agregar el artículo
    final article = Article(
      barcode: barcode,
      alternateCode: alternateCode,
      description: description,
      shortName: shortName,
      price: price,
      isOpenPrice: isOpenPrice,
      priceIncludesIVA: priceIncludesIVA,
    );

    _articles.add(article);
  }

  /// Obtiene la lista de todos los artículos
  Future<List<Article>> getArticles() async {
    // Simular delay de red
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return List.unmodifiable(_articles);
  }

  /// Limpia todos los artículos (útil para testing)
  void clear() {
    _articles.clear();
  }
}
