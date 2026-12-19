import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import 'product_card.dart';

class ProductPromotionCarousel extends StatefulWidget {
  const ProductPromotionCarousel({
    super.key,
    required this.products,
    required this.onProductTap,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;

  @override
  State<ProductPromotionCarousel> createState() =>
      _ProductPromotionCarouselState();
}

class _ProductPromotionCarouselState extends State<ProductPromotionCarousel> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final products = widget.products.take(3).toList();
    if (products.isEmpty) return const SizedBox.shrink();

    final activePage = _currentPage.clamp(0, products.length - 1);
    final pageKey = ValueKey(products.map((product) => product.id).join(','));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 148,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                key: pageKey,
                itemCount: products.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final product = products[index];
                  return _PromotionSlide(
                    product: product,
                    onTap: () => widget.onProductTap(product),
                  );
                },
              ),
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    products.length,
                    (index) => Container(
                      width: activePage == index ? 8 : 6,
                      height: activePage == index ? 8 : 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: activePage == index ? 1 : 0.6,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionSlide extends StatelessWidget {
  const _PromotionSlide({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: ProductImage(url: product.thumbnail)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xB8000000),
                Color(0x66000000),
                Colors.transparent,
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          top: 16,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF6EEE7),
                  foregroundColor: const Color(0xFF44352E),
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onTap,
                child: const Text('View Details'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
