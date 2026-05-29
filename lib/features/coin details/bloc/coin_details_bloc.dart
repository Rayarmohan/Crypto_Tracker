import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_event.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_state.dart';
import 'package:crypto_tracker/features/coin%20details/data/coin_details_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoinDetailsBloc extends Bloc<CoinDetailsEvent, CoinDetailsState> {
  final CoinDetailsRepository repository;

  CoinDetailsBloc(this.repository) : super(CoinDetailsLoading()) {
    on<FetchCoinDetails>(_onFetch);
  }

  Future<void> _onFetch(FetchCoinDetails event, Emitter<CoinDetailsState> emit) async {
    emit(CoinDetailsLoading());
    try {
      // Fetch coin details and chart data in parallel for speed
      final results = await Future.wait([
        repository.fetchCoinDetails(event.coinId),
        repository.fetchMarketChart(event.coinId, event.days),
      ]);

      final details   = results[0] as Map<String, dynamic>;
      final chartData = results[1] as List<dynamic>;
      final market    = details['market_data'] as Map<String, dynamic>? ?? {};

      double? _d(dynamic v) => v == null ? null : (v as num).toDouble();

      emit(CoinDetailsLoaded(
        name:                  details['name'] as String?,
        symbol:                details['symbol'] as String?,
        imageUrl:              (details['image'] as Map<String, dynamic>?)?['large'] as String?,
        marketCapRank:         details['market_cap_rank'] as int?,

        currentPrice:          _d(market['current_price']?['usd']),
        priceChangePercent24h: _d(market['price_change_percentage_24h']),
        priceChange7d:         _d(market['price_change_percentage_7d']),
        high24h:               _d(market['high_24h']?['usd']),
        low24h:                _d(market['low_24h']?['usd']),

        marketCap:             _d(market['market_cap']?['usd']),
        totalVolume:           _d(market['total_volume']?['usd']),
        circulatingSupply:     _d(market['circulating_supply']),
        totalSupply:           _d(market['total_supply']),

        ath:                   _d(market['ath']?['usd']),
        atl:                   _d(market['atl']?['usd']),

        chartData: chartData,
      ));
    } catch (e) {
      emit(CoinDetailsError('Failed to load data: ${e.toString()}'));
    }
  }
}