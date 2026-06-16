import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../capture/domain/process_response.dart';
import '../domain/product_model.dart';

class RecordRepository {
  RecordRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  late final String _baseUrl = () {
    final url = dotenv.env['ANDROID_URL'];
    assert(url != null && url.isNotEmpty, 'ANDROID_URL must be set in .env');
    return url!;
  }();

  Future<List<Product>> fetchRecords() async {
    final token = await _getToken();
    final response = await _client.get(
      Uri.parse('$_baseUrl/records/'),
      headers: _headers(token),
    );
    _assertOk(response, 'fetch records');
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(Product.fromJson).toList(growable: false);
  }

  Future<void> deleteRecord(String id) async {
    final token = await _getToken();
    final response = await _client.delete(
      Uri.parse('$_baseUrl/records/$id'),
      headers: _headers(token),
    );
    _assertOk(response, 'delete record', allowed: {200, 204});
  }

  Future<({String filename, List<int> bytes})> exportRecords(String format) async {
    final token = await _getToken();
    final response = await _client.get(
      Uri.parse('$_baseUrl/export/$format'),
      headers: {'Authorization': 'Bearer $token'},
    );
    _assertOk(response, 'export $format');
    final ext = format == 'csv' ? 'csv' : 'xlsx';
    return (filename: 'godash_records.$ext', bytes: response.bodyBytes.toList());
  }

  Future<ProcessResponse> processImages(List<File> images) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/process/'))
      ..headers['Authorization'] = 'Bearer $token';

    for (final file in images) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'files',
          file.path,
          contentType: MediaType.parse(lookupMimeType(file.path) ?? 'image/jpeg'),
        ),
      );
    }

    final response = await http.Response.fromStream(await _client.send(request));
    _assertOk(response, 'process images');
    return ProcessResponse.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> createRecord(Product product) async {
    final token = await _getToken();
    final response = await _client.post(
      Uri.parse('$_baseUrl/records/'),
      headers: _headers(token),
      body: jsonEncode({
        'image_urls': product.imageUrls,
        'imdb_record': {
          'product_name': product.name,
          'category_type': product.category,
          'barcode': product.barcode,
          'segment_type': product.segment,
          'manufacturer': product.manufacturer,
          'brand': product.brand,
          'weight_and_unit': product.weightAndUnit,
          'packaging_type': product.packagingType,
          'country_of_origin': product.countryOfOrigin,
          'promo_messages': product.promoMessages,
        },
      }),
    );
    _assertOk(response, 'create record', allowed: {200, 201});
  }

  Future<void> updateRecord(String id, Product product) async {
    final token = await _getToken();
    final response = await _client.put(
      Uri.parse('$_baseUrl/records/$id'),
      headers: _headers(token),
      body: jsonEncode({
        'image_urls': product.imageUrls,
        'imdb_record': {
          'product_name': product.name,
          'category_type': product.category,
          'barcode': product.barcode,
          'segment_type': product.segment,
          'manufacturer': product.manufacturer,
          'brand': product.brand,
          'weight_and_unit': product.weightAndUnit,
          'packaging_type': product.packagingType,
          'country_of_origin': product.countryOfOrigin,
          'promo_messages': product.promoMessages,
        },
      }),
    );
    _assertOk(response, 'update record', allowed: {200, 204});
  }


  Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User is not authenticated.');
    final token = await user.getIdToken();
    if (token == null) throw Exception('Failed to retrieve auth token.');
    return token;
  }

  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  void _assertOk(
    http.Response response,
    String operation, {
    Set<int> allowed = const {200},
  }) {
    if (!allowed.contains(response.statusCode)) {
      throw Exception(
        'Failed to $operation — HTTP ${response.statusCode}: ${response.body}',
      );
    }
  }
}

final recordRepositoryProvider = Provider<RecordRepository>(
  (ref) => RecordRepository(),
);