import 'package:crypto_tracker/core/api_client.dart';
import 'package:crypto_tracker/features/crypto%20list/data/crypto_model.dart';

class CryptoRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<CryptoModel>> fetchMarketData() async {
    final response = await _apiClient.get('/coins/markets', queryParameters: {
      'vs_currency': 'usd',
      'order': 'market_cap_desc',
      'per_page': 100,
    });
    
    return (response.data as List)
        .map((coin) => CryptoModel.fromJson(coin))
        .toList();
  }
}