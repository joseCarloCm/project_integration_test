import 'package:equatable/equatable.dart';

class Article extends Equatable {
  const Article({
    required this.barcode,
    required this.alternateCode,
    required this.description,
    required this.shortName,
    required this.price,
    required this.isOpenPrice,
    required this.priceIncludesIVA,
  });

  final String barcode;
  final String alternateCode;
  final String description;
  final String shortName;
  final double price;
  final bool isOpenPrice;
  final bool priceIncludesIVA;

  @override
  List<Object?> get props => [
        barcode,
        alternateCode,
        description,
        shortName,
        price,
        isOpenPrice,
        priceIncludesIVA,
      ];

  Article copyWith({
    String? barcode,
    String? alternateCode,
    String? description,
    String? shortName,
    double? price,
    bool? isOpenPrice,
    bool? priceIncludesIVA,
  }) {
    return Article(
      barcode: barcode ?? this.barcode,
      alternateCode: alternateCode ?? this.alternateCode,
      description: description ?? this.description,
      shortName: shortName ?? this.shortName,
      price: price ?? this.price,
      isOpenPrice: isOpenPrice ?? this.isOpenPrice,
      priceIncludesIVA: priceIncludesIVA ?? this.priceIncludesIVA,
    );
  }
}
