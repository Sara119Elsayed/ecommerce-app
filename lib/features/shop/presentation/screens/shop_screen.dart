import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../business/cubit/shop_cubit.dart';
import '../../business/cubit/shop_state.dart';
import '../../data/models/cart.dart';
import '../../data/models/product.dart';
import '../../../profile/business/cubit/profile_cubit.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../wishlist/business/wishlist_controller.dart';
import '../../../wishlist/presentation/screens/wishlist_screen.dart';
import '../widgets/product_card.dart';
import '../widgets/product_category_selector.dart';
import '../widgets/product_promotion_carousel.dart';
import 'product_details_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.userId = 5, this.onSignOut});

  final int userId;
  final VoidCallback? onSignOut;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _tabIndex = 0;

  Future<void> _openProduct(Product product) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShopCubit, ShopState>(
      listenWhen: (previous, current) => previous.message != current.message,
      listener: (context, state) {
        if (state.message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<ShopCubit>().clearMessage();
        }
      },
      builder: (context, state) {
        final showingCart = _tabIndex == 1;
       final showingWishlist = _tabIndex == 2;
        final showingProfile = _tabIndex == 3;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              showingCart
                  ? 'Your cart'
                  : showingProfile
                  ? 'Your profile'
                  : showingWishlist
                  ? 'Wishlist'
                  : 'Everyday Shop',
              style: showingCart || showingProfile || showingWishlist
                  ? null
                  : const TextStyle(fontFamily: 'serif'),
            ),
            actions: [
              if (showingCart)
                PopupMenuButton<String>(
                  tooltip: 'Choose carts',
                  onSelected: (value) => context.read<ShopCubit>().loadCarts(
                    all: value == 'all',
                    force: true,
                  ),
                  itemBuilder: (context) => [
                    CheckedPopupMenuItem(
                      value: 'user',
                      checked: !state.showAllCarts,
                      child: const Text('User 5 carts'),
                    ),
                    CheckedPopupMenuItem(
                      value: 'all',
                      checked: state.showAllCarts,
                      child: const Text('All carts'),
                    ),
                  ],
                ),
              if (showingProfile)
                IconButton(
                  tooltip: 'Refresh profile',
                  onPressed: () =>
                      context.read<ProfileCubit>().loadProfile(widget.userId),
                  icon: const Icon(Icons.refresh),
                ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _buildProductsTab(context, state),
              _buildCartTab(context, state),
               WishlistScreen(
                onOpenProduct: _openProduct,
                onAddToCart: (product) =>
                    context.read<ShopCubit>().addToCart(product),
              ),
              ProfileScreen(userId: widget.userId),
             
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) {
              setState(() => _tabIndex = index);
              if (index == 1) context.read<ShopCubit>().loadCarts();
              if (index == 3) {
                context.read<ProfileCubit>().loadProfile(widget.userId);
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag),
                label: 'Cart',
              ),
               NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Wishlist',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
             
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductsTab(BuildContext context, ShopState state) {
    return Column(
      children: [
        ProductPromotionCarousel(
          products: state.products,
          onProductTap: (product) => _openProduct(product),
        ),
        ProductCategorySelector(
          categories: state.categories,
          selectedCategory: state.category,
          onSelected: context.read<ShopCubit>().updateCategory,
        ),
        if (state.categoryError.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categories unavailable: ${state.categoryError}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        Expanded(child: _buildProductResults(context, state)),
      ],
    );
  }

  Widget _buildProductResults(BuildContext context, ShopState state) {
    if (state.productsLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.productError.isNotEmpty) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        message: state.productError,
        actionLabel: 'Try again',
        onAction: () => context.read<ShopCubit>().loadProducts(),
      );
    }
    if (state.products.isEmpty) {
      return _MessageState(
        icon: Icons.search_off,
        message: 'No products found in this category.',
        actionLabel: 'Clear filters',
        onAction: () {
          context.read<ShopCubit>().updateSearch('');
          context.read<ShopCubit>().updateCategory(null);
        },
      );
    }
    return Consumer<WishlistController>(
      builder: (context, wishlist, _) => RefreshIndicator(
        onRefresh: context.read<ShopCubit>().loadProducts,
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.63,
          ),
          itemCount: state.products.length,
          itemBuilder: (context, index) {
            final product = state.products[index];
            return ProductCard(
              product: product,
              isFavorite: wishlist.isFavorite(product.id),
              onFavorite: () {
                wishlist.toggleWishlist(product);
              },
              onTap: () => _openProduct(product),
              onAdd: () => context.read<ShopCubit>().addToCart(product),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCartTab(BuildContext context, ShopState state) {
    if (state.cartsLoading && state.carts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.cartError.isNotEmpty) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        message: state.cartError,
        actionLabel: 'Try again',
        onAction: () => context.read<ShopCubit>().loadCarts(
          force: true,
          all: state.showAllCarts,
        ),
      );
    }
    if (state.carts.isEmpty) {
      return _MessageState(
        icon: Icons.shopping_bag_outlined,
        message: 'Your cart is empty.',
        actionLabel: 'Load user 5 carts',
        onAction: () =>
            context.read<ShopCubit>().loadCarts(force: true, all: false),
      );
    }
    final carts = state.showAllCarts ? state.carts : [state.carts.first];
    final items = carts.expand((cart) => cart.products).toList();
    if (items.isEmpty) {
      return _MessageState(
        icon: Icons.shopping_bag_outlined,
        message: 'No items in the selected cart.',
        actionLabel: 'Refresh carts',
        onAction: () => context.read<ShopCubit>().loadCarts(
          force: true,
          all: state.showAllCarts,
        ),
      );
    }
    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
    return RefreshIndicator(
      onRefresh: () => context.read<ShopCubit>().loadCarts(
        force: true,
        all: state.showAllCarts,
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.showAllCarts)
            ...carts.map(
              (cart) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Cart ${cart.id} · User ${cart.userId}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ...items.map(_buildCartItem),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal'),
                  Text(
                    '\$${total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: ProductImage(url: item.thumbnail, size: 62),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('${item.quantity} × \$${item.price.toStringAsFixed(2)}'),
        trailing: Text(
          '\$${(item.quantity * item.price).toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
