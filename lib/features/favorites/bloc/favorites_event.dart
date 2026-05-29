abstract class FavoritesEvent {}

class LoadFavorites extends FavoritesEvent {}

class ToggleFavorite extends FavoritesEvent {
  final String coinId;
  ToggleFavorite(this.coinId);
}

class AddFavorite extends FavoritesEvent {
  final String coinId;
  AddFavorite(this.coinId);
}

class RemoveFavorite extends FavoritesEvent {
  final String coinId;
  RemoveFavorite(this.coinId);
}
