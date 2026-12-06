import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Supabase Auth, Storage y PostgREST client.
/// Set SUPABASE_URL and SUPABASE_ANON_KEY
/// with --dart-define at build time; never commit secrets into source.
class ApiService {
  ApiService({
    required this.url,
    required this.anonKey,
    FlutterSecureStorage? storage,
  }) : storage = storage ?? const FlutterSecureStorage() {
    dio = Dio(
      BaseOptions(
        baseUrl: url,
        headers: {
          'apikey': anonKey,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Prefer': 'return=representation',
        },
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 12),
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await this.storage.read(key: 'access_token');

          if (token == null || token.isEmpty) {
            options.headers.remove('Authorization');
          } else {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }
  static const urlFromBuild = String.fromEnvironment('SUPABASE_URL');
  static const keyFromBuild = String.fromEnvironment('SUPABASE_ANON_KEY');

  final String url;
  final String anonKey;
  final FlutterSecureStorage storage;
  late final Dio dio;

  bool get configured =>
      url.startsWith('https://') && anonKey.isNotEmpty;

  Future<bool> hasSession() async =>
      (await storage.read(key: 'access_token'))?.isNotEmpty ?? false;
  Future<Map<String, dynamic>> authenticate(
    String action,
    String email,
    String password,
  ) async {
    final response = await dio.post(
      '/auth/v1/$action',
      data: {
        'email': email,
        'password': password,
      },
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final token = body['access_token'];

    if (token is String) {
      await storage.write(
        key: 'access_token',
        value: token,
      );
    }

    return body;
  }

  Future<void> signOut() async {
    try {
      await dio.post('/auth/v1/logout');
    } finally {
      await storage.delete(key: 'access_token');
    }
  }
  Future<List<dynamic>> select(
    String table, {
    String query = 'select=*',
  }) async =>
      (await dio.get(
        '/rest/v1/$table',
        queryParameters: Uri.splitQueryString(query),
      )).data as List<dynamic>;
  Future<void> insert(
    String table,
    Map<String, dynamic> values,
  ) async {
    await dio.post(
      '/rest/v1/$table',
      data: values,
    );
  }

  Future<Map<String, dynamic>> insertReturning(
    String table,
    Map<String, dynamic> values,
  ) async {
    final response = await dio.post(
      '/rest/v1/$table',
      data: values,
    );

    if (response.data is List &&
        (response.data as List).isNotEmpty) {
      return Map<String, dynamic>.from(
        (response.data as List).first,
      );
    }

    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data);
    }

    throw Exception(
      'No se pudo recuperar el producto creado.',
    );
  }
  Future<String> uploadProductImage({
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    const bucket = 'product-images';

    final safeFileName = Uri.encodeComponent(fileName);

    await dio.post(
      '/storage/v1/object/$bucket/$safeFileName',
      data: bytes,
      options: Options(
        headers: {
          'Content-Type': contentType,
          'x-upsert': 'false',
        },
      ),
    );

    final baseUrl = url.endsWith('/')
        ? url.substring(0, url.length - 1)
        : url;

    return '$baseUrl/storage/v1/object/public/$bucket/$safeFileName';
  }
  Future<void> patch(
    String table,
    String id,
    Map<String, dynamic> values,
  ) async {
    await dio.patch(
      '/rest/v1/$table',
      queryParameters: {
        'id': 'eq.$id',
      },
      data: values,
    );
  }
  Future<void> delete(
    String table,
    String id,
  ) async {
    await dio.delete(
      '/rest/v1/$table',
      queryParameters: {
        'id': 'eq.$id',
      },
    );
  }
}
