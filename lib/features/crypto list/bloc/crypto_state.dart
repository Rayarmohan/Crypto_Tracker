import '../data/crypto_model.dart';

abstract class CryptoState {}
class CryptoInitial extends CryptoState {}
class CryptoLoading extends CryptoState {}
class CryptoLoaded extends CryptoState {
  final List<CryptoModel> coins;
  CryptoLoaded(this.coins);
}
class CryptoError extends CryptoState {
  final String message;
  CryptoError(this.message);
}