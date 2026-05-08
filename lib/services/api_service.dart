import 'dart:convert';

import 'package:examen_crud_api/models/category.dart';
import 'package:examen_crud_api/models/product.dart';
import 'package:examen_crud_api/models/provider_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = '143.198.118.203:8100';
  static const String _user = 'test';
  static const String _pass = 'test2023';

  Map<String, String> get _headers {
    final String credentials = base64Encode(
      utf8.encode('$_user:$_pass'),
    );

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Basic $credentials',
    };
  }

  List<dynamic> _extractList(dynamic decodedBody) {
    if (decodedBody is List) {
      return decodedBody;
    }

    if (decodedBody is Map<String, dynamic>) {
      for (final value in decodedBody.values) {
        if (value is List) {
          return value;
        }
      }
    }

    return [];
  }

  void _validateResponse(http.Response response, String message) {
    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 204) {
      return;
    }

    throw Exception(
      '$message Código: ${response.statusCode}. Respuesta: ${response.body}',
    );
  }

  // =========================================================
  // CATEGORÍAS
  // =========================================================

  Future<List<Category>> getCategories() async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/category_list_rest/',
    );

    final http.Response response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(response.body);
      final List<dynamic> data = _extractList(decodedBody);

      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => Category.fromJson(item))
          .toList();
    }

    throw Exception(
      'No se pudieron cargar las categorías. Código: ${response.statusCode}. Respuesta: ${response.body}',
    );
  }

  Future<void> addCategory(String name) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/category_add_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'category_name': name,
      }),
    );

    _validateResponse(response, 'No se pudo agregar la categoría.');
  }

  Future<void> updateCategory(Category category) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/category_edit_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'category_id': category.id,
        'category_name': category.name,
        'category_state': category.state,
      }),
    );

    _validateResponse(response, 'No se pudo editar la categoría.');
  }

  Future<void> deleteCategory(int categoryId) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/category_del_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'category_id': categoryId,
      }),
    );

    _validateResponse(response, 'No se pudo eliminar la categoría.');
  }

  // =========================================================
  // PROVEEDORES
  // =========================================================

  Future<List<ProviderModel>> getProviders() async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/provider_list_rest/',
    );

    final http.Response response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(response.body);
      final List<dynamic> data = _extractList(decodedBody);

      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => ProviderModel.fromJson(item))
          .toList();
    }

    throw Exception(
      'No se pudieron cargar los proveedores. Código: ${response.statusCode}. Respuesta: ${response.body}',
    );
  }

  Future<void> addProvider({
    required String name,
    required String lastName,
    required String email,
  }) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/provider_add_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'provider_name': name,
        'provider_last_name': lastName,
        'provider_mail': email,
        'provider_state': 'Activo',
      }),
    );

    _validateResponse(response, 'No se pudo agregar el proveedor.');
  }

  Future<void> updateProvider(ProviderModel provider) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/provider_edit_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'provider_id': provider.id,
        'provider_name': provider.name,
        'provider_last_name': provider.lastName,
        'provider_mail': provider.email,
        'provider_state': provider.state,
      }),
    );

    _validateResponse(response, 'No se pudo editar el proveedor.');
  }

  Future<void> deleteProvider(int providerId) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/provider_del_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'provider_id': providerId,
      }),
    );

    _validateResponse(response, 'No se pudo eliminar el proveedor.');
  }

  // =========================================================
  // PRODUCTOS
  // =========================================================

  Future<List<Product>> getProducts() async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/product_list_rest/',
    );

    final http.Response response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(response.body);
      final List<dynamic> data = _extractList(decodedBody);

      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => Product.fromJson(item))
          .toList();
    }

    throw Exception(
      'No se pudieron cargar los productos. Código: ${response.statusCode}. Respuesta: ${response.body}',
    );
  }

  Future<void> addProduct({
    required String name,
    required int price,
    required String image,
  }) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/product_add_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'product_name': name,
        'product_price': price,
        'product_image': image,
      }),
    );

    _validateResponse(response, 'No se pudo agregar el producto.');
  }

  Future<void> updateProduct(Product product) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/product_edit_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'product_id': product.id,
        'product_name': product.name,
        'product_price': product.price,
        'product_image': product.image,
        'product_state': product.state,
      }),
    );

    _validateResponse(response, 'No se pudo editar el producto.');
  }

  Future<void> deleteProduct(int productId) async {
    final Uri url = Uri.http(
      _baseUrl,
      '/ejemplos/product_del_rest/',
    );

    final http.Response response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'product_id': productId,
      }),
    );

    _validateResponse(response, 'No se pudo eliminar el producto.');
  }
}