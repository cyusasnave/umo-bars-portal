import 'access_token_store.dart';

abstract interface class AccessTokenProvider {
  Future<String?> getAccessToken();
}

class StoreAccessTokenProvider implements AccessTokenProvider {
  const StoreAccessTokenProvider({required this.store});

  final AccessTokenStore store;

  @override
  Future<String?> getAccessToken() {
    return store.readAccessToken();
  }
}
