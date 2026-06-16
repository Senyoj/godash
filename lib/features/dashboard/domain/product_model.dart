
class Product {
  final String id;
  final String name;
  final String barcode;
  final String category;
  final String segment;
  final String manufacturer;
  final String brand;
  final String weightAndUnit;
  final String packagingType;
  final String countryOfOrigin;
  final String promoMessages;
  final List<String> imageUrls;
  final List<String> flags;

  String get imageUrl => imageUrls.isNotEmpty ? imageUrls.first : '';

  bool get needsReview => flags.isNotEmpty;

  const Product({
    required this.id,
    required this.name,
    required this.barcode,
    required this.category,
    required this.segment,
    required this.manufacturer,
    required this.brand,
    required this.weightAndUnit,
    required this.packagingType,
    required this.countryOfOrigin,
    required this.promoMessages,
    required this.imageUrls,
    required this.flags,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final imdb = (json['imdb_record'] as Map<String, dynamic>?) ?? {};

    final List<String> parsedImages = _parseImageUrls(json, imdb);
    final List<String> parsedFlags = (json['flags'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return Product(
      id: (json['id'] ?? '').toString(),
      name: (imdb['product_name'] ?? 'Unknown Product').toString(),
      barcode: (imdb['barcode'] ?? 'No barcode').toString(),
      category: (imdb['category_type'] ?? 'Uncategorized').toString(),
      segment: (imdb['segment_type'] ?? '').toString(),
      manufacturer: (imdb['manufacturer'] ?? '').toString(),
      brand: (imdb['brand'] ?? '').toString(),
      weightAndUnit: (imdb['weight_and_unit'] ?? '').toString(),
      packagingType: (imdb['packaging_type'] ?? '').toString(),
      countryOfOrigin: (imdb['country_of_origin'] ?? '').toString(),
      promoMessages: (imdb['promo_messages'] ?? '').toString(),
      imageUrls: parsedImages,
      flags: parsedFlags,
    );
  }

  static List<String> _parseImageUrls(
    Map<String, dynamic> json,
    Map<String, dynamic> imdb,
  ) {
    final dynamic rawUrls = json['image_urls'] ?? imdb['image_urls'];
    if (rawUrls is List) {
      return rawUrls
          .whereType<Object>()
          .map((e) => e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final single = (json['image_url'] ?? imdb['image_url'])?.toString();
    if (single != null && single.isNotEmpty) return [single];

    return const [];
  }



  Product copyWith({
    String? id,
    String? name,
    String? barcode,
    String? category,
    String? segment,
    String? manufacturer,
    String? brand,
    String? weightAndUnit,
    String? packagingType,
    String? countryOfOrigin,
    String? promoMessages,
    List<String>? imageUrls,
    List<String>? flags,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      segment: segment ?? this.segment,
      manufacturer: manufacturer ?? this.manufacturer,
      brand: brand ?? this.brand,
      weightAndUnit: weightAndUnit ?? this.weightAndUnit,
      packagingType: packagingType ?? this.packagingType,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      promoMessages: promoMessages ?? this.promoMessages,
      imageUrls: imageUrls ?? this.imageUrls,
      flags: flags ?? this.flags,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
