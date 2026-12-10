import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yecontinuity/core/constants.dart';

import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: ApiConstants.headers,
    ),
  );

  // O bypass do certificado de desenvolvimento está em
  // core/dev_http_overrides.dart (ativado no main.dart, só em debug).

  // Logs só em debug. Os cabeçalhos não são registados para o token
  // (Authorization) nunca aparecer na consola.
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      ),
    );
  }

  return dio;
});

final authenticatedDioProvider = Provider<Dio>((ref) {
  final authState = ref.watch(authProvider);
  final dio = ref.watch(dioProvider);
  const String authString = 'Authorization';

  final token = authState is AuthStateAuthenticated
      ? authState.user.token
      : null;

  if (token != null) {
    dio.options.headers[authString] = 'Bearer $token';
  } else {
    dio.options.headers.remove(authString);
  }

  return dio;
});
