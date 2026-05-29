class FavoritesState {
  final Set<String> favoriteCoinIds;

  const FavoritesState({this.favoriteCoinIds = const {}});

  FavoritesState copyWith({Set<String>? favoriteCoinIds}) {
    return FavoritesState(
      favoriteCoinIds: favoriteCoinIds ?? this.favoriteCoinIds,
    );
  }

  bool isFavorite(String coinId) => favoriteCoinIds.contains(coinId);
}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  const FavoritesLoaded(Set<String> ids) : super(favoriteCoinIds: ids);
}

class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message, [Set<String>? currentFavorites])
    : super(favoriteCoinIds: currentFavorites ?? const {});
}
