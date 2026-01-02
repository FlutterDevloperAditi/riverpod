// ============================================================================
// Product Card Widget
// ============================================================================
// Location: lib/presentation/widgets/product_card.dart
// Purpose: Display product in a card layout with tap to view details
// 
// This widget:
// - Shows product thumbnail, title, description, and price
// - Navigates to ProductDetailScreen on tap
// - Uses Hero animation for smooth image transition
// - Follows Material 3 design
// 
// Students: Modify this widget to:
// - Add favorite button
// - Add "Add to Cart" quick action
// - Show product rating/reviews
// - Add discount badge
// ============================================================================

import 'package:flutter/material.dart';

import '../../domain/entities/product/product.dart';
import '../../presentation/screens/product/product_detail_screen.dart';

/// Product card widget that displays product information in a list.
/// 
/// This widget is used in the home screen's product list.
/// Tapping on the card navigates to the product detail screen.
/// 
/// Features:
/// - Hero animation on product image
/// - InkWell for tap effect
/// - Material 3 Card design
/// - Responsive layout
/// 
/// Students: Enhance this card by:
/// - Adding a "Quick View" button
/// - Showing stock status
/// - Adding product category tag
/// - Implementing swipe actions (favorite, cart)
class ProductCard extends StatelessWidget {
  /// The product to display in this card
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Navigate to product detail screen on tap
        // Students: This is how you navigate between screens
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: product),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image with Hero animation
              // Hero tag must match the one in ProductDetailScreen
              Hero(
                tag: 'product_${product.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product.thumbnailUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.image_not_supported,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    // Loading indicator while image loads
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Product details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product title
                    Text(
                      product.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    
                    // Product description
                    Text(
                      product.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Price and tap hint
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Price
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        // Tap hint icon
                        Icon(
                          Icons.chevron_right,
                          color: colorScheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


