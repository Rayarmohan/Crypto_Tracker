import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/crypto_repository.dart';
import 'crypto_event.dart';
import 'crypto_state.dart';

class CryptoBloc extends Bloc<CryptoEvent, CryptoState> {
  final CryptoRepository repository;

  CryptoBloc(this.repository) : super(CryptoInitial()) {
    on<FetchCryptoList>((event, emit) async {
      emit(CryptoLoading());
      try {
        final coins = await repository.fetchMarketData();
        emit(CryptoLoaded(coins));
      } catch (e) {
        emit(CryptoError("Failed to fetch coins: ${e.toString()}"));
      }
    });
  }
}