import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../business/cubit/shop_cubit.dart';
import '../../business/cubit/shop_state.dart';
import '../../data/models/product.dart';
import '../../../wishlist/business/wishlist_controller.dart';
import '../widgets/product_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShopCubit>().loadProduct(widget.product.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCubit, ShopState>(
      builder: (context, state) {
        final product = state.selectedProduct;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Product details'),
            actions: [
              if (product != null)
                Consumer<WishlistController>(
                  builder: (context, wishlist, _) {
                    final favorite = wishlist.isFavorite(product.id);
                    return IconButton(
                      tooltip: favorite
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      onPressed: () {
                        wishlist.toggleWishlist(product);
                      },
                      icon: Icon(
                        favorite ? Icons.favorite : Icons.favorite_border,
                        color: favorite
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                    );
                  },
                ),
            ],
          ),
          body: _buildDetails(context, state, product),
        );
      },
    );
  }

  Widget _buildDetails(
    BuildContext context,
    ShopState state,
    Product? product,
  ) {
    if (state.selectedProductLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.detailError.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.detailError, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    context.read<ShopCubit>().loadProduct(widget.product.id),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    if (product == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (product.thumbnail.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1.1,
              child: ProductImage(url: product.thumbnail),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          product.title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(product.description),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          children: [
            Chip(label: Text(product.category)),
            Chip(label: Text('Rating ${product.rating.toStringAsFixed(1)}')),
            Chip(label: Text('${product.stock} in stock')),
          ],
        ),
      ],
    );
  }
}
