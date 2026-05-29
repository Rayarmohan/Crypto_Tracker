import 'package:crypto_tracker/core/api_client.dart';

class CoinDetailsRepository {
  final ApiClient _apiClient = ApiClient();

  /// Fetches full coin data: price, symbol, name, image, market data, ATH, supply, etc.
  /// Uses GET /coins/{id}  (CoinGecko)
  Future<Map<String, dynamic>> fetchCoinDetails(String coinId) async {
    final response = await _apiClient.get('/coins/$coinId', queryParameters: {
      'localization': 'false',
      'tickers': 'false',
      'market_data': 'true',
      'community_data': 'false',
      'developer_data': 'false',
      'sparkline': 'false',
    });
    return response.data as Map<String, dynamic>;
  }

  /// Fetches historical price data for the chart.
  /// Uses GET /coins/{id}/market_chart  (CoinGecko)
  /// [days] can be '1', '7', '30', '90', '365', or 'max'
  Future<List<dynamic>> fetchMarketChart(String coinId, String days) async {
    // For very short intervals (< 1 day) use a finer granularity
    final Map<String, dynamic> params = {
      'vs_currency': 'usd',
      'days': days,
    };
    // CoinGecko auto-selects interval; explicit interval only on paid plans
    final response = await _apiClient.get(
      '/coins/$coinId/market_chart',
      queryParameters: params,
    );
    return response.data['prices'] as List<dynamic>;
  }
}