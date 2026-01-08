import 'package:flutter/material.dart';

class FavoritesProvider extends ChangeNotifier {
  final Set<String> _favoritePetIds = {};

  Set<String> get favoritePetIds => _favoritePetIds;

  bool isFavorite(String petId) {
    return _favoritePetIds.contains(petId);
  }

  void toggleFavorite(String petId) {
    if (_favoritePetIds.contains(petId)) {
      _favoritePetIds.remove(petId);
    } else {
      _favoritePetIds.add(petId);
    }
    notifyListeners();
  }
}
