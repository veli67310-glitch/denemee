import '../models/ulke.dart';
import '../data/ulke_data.dart';

class FavoritesService {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  List<dynamic> _favoriteItems = [];
  bool _isLoaded = false;

  List<dynamic> get favoriteItems {
    if (!_isLoaded) {
      loadFavoritesFromData();
    }
    return _favoriteItems;
  }

  void addToFavorites(dynamic item) {
    if (!_favoriteItems.contains(item)) {
      _favoriteItems.add(item);
      _updateItemFavoriteStatus(item, true);
    }
  }

  void removeFromFavorites(dynamic item) {
    _favoriteItems.remove(item);
    _updateItemFavoriteStatus(item, false);
  }

  bool isFavorite(dynamic item) {
    return _favoriteItems.contains(item);
  }

  void toggleFavorite(dynamic item) {
    if (isFavorite(item)) {
      removeFromFavorites(item);
    } else {
      addToFavorites(item);
    }
  }

  void _updateItemFavoriteStatus(dynamic item, bool isFavorite) {
    if (item is GezilecekYer) {
      item.isFavorite = isFavorite;
    } else if (item is Otel) {
      item.isFavorite = isFavorite;
    } else if (item is Lokanta) {
      item.isFavorite = isFavorite;
    }
  }

  List<GezilecekYer> getFavoriteGezilecekYerler() {
    return _favoriteItems.whereType<GezilecekYer>().toList();
  }

  List<Otel> getFavoriteOteller() {
    return _favoriteItems.whereType<Otel>().toList();
  }

  List<Lokanta> getFavoriteLokantalar() {
    return _favoriteItems.whereType<Lokanta>().toList();
  }

  void loadFavoritesFromData() {
    if (_isLoaded) return;
    
    _favoriteItems.clear();
    final ulkeler = UlkeData.getUlkeler();
    
    for (var ulke in ulkeler) {
      for (var yer in ulke.dogalGuzellikler) {
        if (yer.isFavorite) {
          _favoriteItems.add(yer);
        }
      }
      for (var yer in ulke.beseriGuzellikler) {
        if (yer.isFavorite) {
          _favoriteItems.add(yer);
        }
      }
      for (var otel in ulke.oteller) {
        if (otel.isFavorite) {
          _favoriteItems.add(otel);
        }
      }
      for (var lokanta in ulke.lokantalar) {
        if (lokanta.isFavorite) {
          _favoriteItems.add(lokanta);
        }
      }
    }
    _isLoaded = true;
  }
}