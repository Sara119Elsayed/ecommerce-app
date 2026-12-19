import 'package:flutter/material.dart';

class ProductCategorySelector extends StatelessWidget {
  const ProductCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              'Categories',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryItem(
                  label: 'All',
                  icon: Icons.grid_view_rounded,
                  selected: selectedCategory == null,
                  onTap: () => onSelected(null),
                ),
                ...categories.map(
                  (category) => _CategoryItem(
                    label: _formatCategory(category),
                    icon: _categoryIcon(category),
                    selected: selectedCategory == category,
                    onTap: () => onSelected(category),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCategory(String category) => category
      .split('-')
      .map(
        (word) =>
            word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');

  IconData _categoryIcon(String category) {
    final value = category.toLowerCase();
    if (value.contains('phone')) return Icons.phone_iphone;
    if (value.contains('laptop') || value.contains('computer')) {
      return Icons.laptop_mac;
    }
    if (value.contains('beauty') || value.contains('fragrance')) {
      return Icons.spa_outlined;
    }
    if (value.contains('furniture') || value.contains('decoration')) {
      return Icons.chair_outlined;
    }
    if (value.contains('grocer') || value.contains('food')) {
      return Icons.shopping_basket_outlined;
    }
    if (value.contains('shirt') || value.contains('clothing')) {
      return Icons.checkroom_outlined;
    }
    return Icons.category_outlined;
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: 68,
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label category',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: selected
                    ? colors.primary
                    : const Color(0xFF4A372F),
                child: Icon(icon, color: const Color(0xFFFFF7EF), size: 23),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
