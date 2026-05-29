abstract class CoinDetailsEvent {}

class FetchCoinDetails extends CoinDetailsEvent {
  final String coinId;
  final String days; // '1', '7', '30', '90', '365', 'max'
  FetchCoinDetails(this.coinId, [this.days = '1']);
}