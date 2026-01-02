// ============================================================================
// Product Detail Screen
// ============================================================================
// Location: lib/presentation/screens/product_detail_screen.dart
// Purpose: Display detailed product information
// 
// This screen shows:
// - Product image (full-width)
// - Product title and price
// - Product description
// - Beautiful Material 3 design
// 
// Students: Modify this screen to:
// - Add more product details (rating, stock, category)
// - Add "Add to Cart" button
// - Add image gallery
// - Add reviews section
// ============================================================================

import 'package:flutter/material.dart';
import '../../../domain/entities/product/product.dart';

/// Product detail screen that displays comprehensive product information.
/// 
/// This screen is navigated to when user taps on a product card.
/// It receives a Product entity and displays all its details in a
/// beautiful, scrollable layout.
/// 
/// Features:
/// - Hero animation on product image
/// - Scrollable content
/// - Material 3 design with cards
/// - Responsive layout
/// 
/// Students: Enhance this screen by:
/// - Adding image carousel for multiple images
/// - Implementing "Add to Favorites" button
/// - Adding "Share" functionality
/// - Showing related products
/// - Adding product reviews
class ProductDetailScreen extends StatelessWidget {
  /// The product to display details for
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      // Custom app bar with transparent background over image
      body: CustomScrollView(
        slivers: [
          // App bar with product image as background
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: colorScheme.surface,
            // Back button
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            // Product image as flexible space
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Product image with hero animation
                  Hero(
                    tag: 'product_${product.id}',
                    child: Image.network(
                      product.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 100,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: colorScheme.surfaceContainerHighest,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Gradient overlay for better text visibility
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Product details content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price and title section
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Product title
                      Text(
                        product.title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Product ID
                      Text(
                        'Product #${product.id}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Divider(height: 1),
                
                // Description section
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Description',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Divider(height: 1),
                
                // Features section (placeholder)
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.stars_outlined,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Features',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureItem(
                        context,
                        Icons.verified_outlined,
                        'Authentic Product',
                        'Guaranteed genuine quality',
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.local_shipping_outlined,
                        'Fast Delivery',
                        'Ships within 2-3 business days',
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.replay_outlined,
                        'Easy Returns',
                        '30-day return policy',
                      ),
                      _buildFeatureItem(
                        context,
                        Icons.support_agent_outlined,
                        '24/7 Support',
                        'Customer service available',
                      ),
                    ],
                  ),
                ),
                
                // Bottom spacing for FAB
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      
      // Floating action button for "Add to Cart" (placeholder)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Implement add to cart
          // Students: Add cart functionality here
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${product.title} added to cart!'),
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'VIEW CART',
                onPressed: () {
                  // Navigate to cart screen
                },
              ),
            ),
          );
        },
        icon: const Icon(Icons.shopping_cart_outlined),
        label: const Text('Add to Cart'),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  /// Builds a feature item with icon, title, and subtitle.
  /// 
  /// Students: This is a helper method to avoid code duplication.
  /// You can create similar helper methods for other UI components.
  Widget _buildFeatureItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
