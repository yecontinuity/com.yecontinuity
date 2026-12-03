// lib/ui/feature/profile/providers/profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yecontinuity/core/constants.dart';
import 'package:yecontinuity/core/dio_client.dart';
import 'package:yecontinuity/domain/produts/product.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/profile/models/profile_models.dart';

const _meEndpoint = 'api/users/me';
const _donationsEndpoint = 'api/users/donations';

/// Logged-in user. Watching `authProvider` makes the cache reset on
/// login/logout, so one user never sees another user's data.
final profileProvider = FutureProvider<UserProfile>((ref) async {
  ref.watch(authProvider);
  final dio = ref.watch(authenticatedDioProvider);

  final response = await dio.get('${ApiConstants.baseUrl}/$_meEndpoint');
  return UserProfile.fromJson(response.data as Map<String, dynamic>);
});

/// Items the user has donated on the platform.
final donatedProductsProvider = FutureProvider<List<Product>>((ref) async {
  ref.watch(authProvider);
  final dio = ref.watch(authenticatedDioProvider);

  final response = await dio.get('${ApiConstants.baseUrl}/$_donationsEndpoint');
  final items = response.data['items'] as List<dynamic>;

  return items
      .map((json) => Product.fromJson(json as Map<String, dynamic>))
      .toList();
});
