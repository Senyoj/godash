import '../../dashboard/domain/product_model.dart';

class ProcessResponse {
  final List<String> imageUrls;
  final List<String> flags;
  final Product productDraft;

  ProcessResponse({
    required this.imageUrls,
    required this.flags,
    required this.productDraft,
  });

  factory ProcessResponse.fromJson(Map<String, dynamic> json) {
    final imdbRecord = json['imdb_record'] as Map<String, dynamic>;
    
    final List<String> urls = (json['image_urls'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final draft = Product(
      id: '',
      name: imdbRecord['product_name'] ?? '',
      category: imdbRecord['category_type'] ?? '',
      imageUrls: urls,
      barcode: imdbRecord['barcode'] ?? '',
      segment: imdbRecord['segment_type'] ?? '',
      manufacturer: imdbRecord['manufacturer'] ?? '',
      brand: imdbRecord['brand'] ?? '',
      weightAndUnit: imdbRecord['weight_and_unit'] ?? '',
      packagingType: imdbRecord['packaging_type'] ?? '',
      countryOfOrigin: imdbRecord['country_of_origin'] ?? '',
      promoMessages: imdbRecord['promo_messages'] ?? '', flags: [],
    );

    return ProcessResponse(
      imageUrls: urls,
      flags: (json['flags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      productDraft: draft,
    );
  }
}
