abstract class CoinDetailsState {}

class CoinDetailsLoading extends CoinDetailsState {}

class CoinDetailsError extends CoinDetailsState {
  final String message;
  CoinDetailsError(this.message);
}

class CoinDetailsLoaded extends CoinDetailsState {
  // ── Identity ──────────────────────────────────────────────────────────────
  final String? name;
  final String? symbol;
  final String? imageUrl;
  final int?    marketCapRank;

  // ── Price ─────────────────────────────────────────────────────────────────
  final double? currentPrice;
  final double? priceChangePercent24h;
  final double? priceChange7d;           // % 7-day change
  final double? high24h;
  final double? low24h;

  // ── Market ────────────────────────────────────────────────────────────────
  final double? marketCap;
  final double? totalVolume;
  final double? circulatingSupply;
  final double? totalSupply;

  // ── ATH / ATL ─────────────────────────────────────────────────────────────
  final double? ath;
  final double? atl;

  // ── Chart ─────────────────────────────────────────────────────────────────
  final List<dynamic> chartData;

  CoinDetailsLoaded({
    this.name,
    this.symbol,
    this.imageUrl,
    this.marketCapRank,
    this.currentPrice,
    this.priceChangePercent24h,
    this.priceChange7d,
    this.high24h,
    this.low24h,
    this.marketCap,
    this.totalVolume,
    this.circulatingSupply,
    this.totalSupply,
    this.ath,
    this.atl,
    required this.chartData,
  });
}