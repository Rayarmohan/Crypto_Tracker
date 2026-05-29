import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favorites_repository.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final FavoritesRepository repository;

  FavoritesBloc(this.repository) : super(FavoritesInitial()) {
    on<LoadFavorites>((event, emit) async {
      try {
        final ids = await repository.getFavorites();
        emit(FavoritesLoaded(ids));
      } catch (e) {
        emit(FavoritesError('Failed to load favorites: ${e.toString()}'));
      }
    });

    on<ToggleFavorite>((event, emit) async {
      final current = state.favoriteCoinIds;
      try {
        if (current.contains(event.coinId)) {
          final updated = Set<String>.from(current)..remove(event.coinId);
          await repository.removeFavorite(event.coinId);
          emit(FavoritesLoaded(updated));
        } else {
          final updated = Set<String>.from(current)..add(event.coinId);
          await repository.addFavorite(event.coinId);
          emit(FavoritesLoaded(updated));
        }
      } catch (e) {
        emit(FavoritesError('Failed to toggle favorite: ${e.toString()}', current));
      }
    });

    on<AddFavorite>((event, emit) async {
      final current = state.favoriteCoinIds;
      if (current.contains(event.coinId)) return;
      try {
        final updated = Set<String>.from(current)..add(event.coinId);
        await repository.addFavorite(event.coinId);
        emit(FavoritesLoaded(updated));
      } catch (e) {
        emit(FavoritesError('Failed to add favorite: ${e.toString()}', current));
      }
    });

    on<RemoveFavorite>((event, emit) async {
      final current = state.favoriteCoinIds;
      if (!current.contains(event.coinId)) return;
      try {
        final updated = Set<String>.from(current)..remove(event.coinId);
        await repository.removeFavorite(event.coinId);
        emit(FavoritesLoaded(updated));
      } catch (e) {
        emit(FavoritesError('Failed to remove favorite: ${e.toString()}', current));
      }
    });
  }
}
