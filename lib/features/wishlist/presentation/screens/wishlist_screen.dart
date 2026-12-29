
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shop/data/models/product.dart';
import '../../../shop/presentation/widgets/product_card.dart';
import '../../business/wishlist_controller.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({
    super.key,
    required this.onOpenProduct,
    required this.onAddToCart,
  });

  final ValueChanged<Product> onOpenProduct;
  final ValueChanged<Product> onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Consumer<WishlistController>(
      builder: (context, wishlist, child) {
        
        if (wishlist.wishlist.isEmpty) {
          return const Center(
            child: Text('Your wishlist is empty ❤️'),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.63,
          ),
          itemCount: wishlist.wishlist.length,
          itemBuilder: (context, index) {
            final product = wishlist.wishlist[index];

            return ProductCard(
              product: product,
              isFavorite: true,

              onFavorite: () {
                wishlist.toggleWishlist(product);
              },

              onTap: () {
                onOpenProduct(product);
              },

              onAdd: () {
                onAddToCart(product);
              },
            );
          },
        );
      },
    );
  }
}
