
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shop/data/models/product.dart';

class WishlistController extends ChangeNotifier {
  final SharedPreferences preferences;

  WishlistController(this.preferences);

  List<Product> wishlist = [];

  Future<void> load() async {
    final savedProducts =
        preferences.getStringList('wishlist') ?? [];

    wishlist = savedProducts.map((item) {
      return Product.fromJson(jsonDecode(item));
    }).toList();

    notifyListeners();
  }

  bool isFavorite(int productId) {
    return wishlist.any((product) => product.id == productId);
  }

 Future<void> toggleWishlist(Product product) async {
    if (isFavorite(product.id)) {
      wishlist.removeWhere((item) => item.id == product.id);
    } else {
      wishlist.add(product);
    }

    final savedProducts = wishlist.map((product) {
      return jsonEncode(product.toJson());
    }).toList();

    await preferences.setStringList('wishlist', savedProducts);

    notifyListeners();
  }

  Future<void> clearWishlist() async {
    wishlist.clear();

    await preferences.remove('wishlist');

    notifyListeners();
  }
}
