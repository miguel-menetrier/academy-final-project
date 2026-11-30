import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/product.dart';
import '../../../../l10n/app_localizations.dart';
import 'provider/products_provider.dart';

/// Screen displaying catalog products with thumbnails, pull-to-refresh,
/// retry on load failure, and navigation to product creation or details.
class ProductsListPage extends StatefulWidget {
  /// Creates a [ProductsListPage].
  const ProductsListPage({super.key});

  @override
  State<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends State<ProductsListPage> {
  static const double _thumbnailSize = 50;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductsProvider>().loadProducts();
    });
  }

  Future<void> _openProductDetail({int? productId}) async {
    final provider = context.read<ProductsProvider>();
    await Navigator.pushNamed(
      context,
      '/product-detail',
      arguments: productId,
    );
    if (!mounted) return;
    await provider.loadProducts();
  }

  String? _resolveFirstImagePath(Product product) {
    final images = product.images;
    if (images == null || images.isEmpty) {
      return null;
    }
    return images.first.imagePath;
  }

  Widget _buildThumbnail(BuildContext context, String? imagePath) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800] : Colors.grey[200];

    final hasValidFile =
        imagePath != null &&
            imagePath.trim().isNotEmpty &&
            File(imagePath).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: SizedBox(
        width: _thumbnailSize,
        height: _thumbnailSize,
        child: hasValidFile
            ? Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: placeholderColor,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.grey,
              size: 24,
            ),
          ),
        )
            : Container(
          color: placeholderColor,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 24,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.productsListTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refreshTooltip,
            onPressed: () => context.read<ProductsProvider>().loadProducts(),
          ),
        ],
      ),
      body: Consumer<ProductsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 12),

                  ],
                ),
              ),
            );
          }

          if (provider.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.noProductsFound,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openProductDetail,
                    icon: const Icon(Icons.add),
                    label: Text(loc.addProductButton),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadProducts,
            child: ListView.builder(
              itemCount: provider.products.length,
              padding: const EdgeInsets.all(12.0),
              itemBuilder: (context, index) {
                final product = provider.products[index];
                final imagePath = _resolveFirstImagePath(product);

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.symmetric(vertical: 6.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    leading: _buildThumbnail(context, imagePath),
                    title: Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(loc.productBrandLabel(product.brand)),
                        const SizedBox(height: 2),
                        Text(
                          loc.productPriceLabel(product.price.
                          toStringAsFixed(2)),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openProductDetail(productId: product.id),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openProductDetail,
        child: const Icon(Icons.add),
      ),
    );
  }
}