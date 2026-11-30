import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import 'provider/produtcs_detail_provider.dart';

/// Detail and creation screen for a product, supporting image picking, gallery
/// preview, form editing, and deletion.
class ProductDetailPage extends StatefulWidget {
  /// Identifier of an existing product to load, or `null` to create a new one.
  final int? productId;

  /// Creates a [ProductDetailPage] for the optional [productId].
  const ProductDetailPage({super.key, this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  static const double _imageTileSize = 116;
  static const double _minGalleryScale = 0.8;
  static const double _maxGalleryScale = 4.0;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  late bool _isEditing;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.productId == null;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<ProductDetailProvider>();
      await provider.loadProduct(widget.productId);
      if (!mounted) return;
      if (widget.productId != null) {
        _populateFields(provider);
      }
    });
  }

  void _populateFields(ProductDetailProvider provider) {
    final product = provider.product;
    if (product != null) {
      _nameController.text = product.name;
      _brandController.text = product.brand;
      _barcodeController.text = product.barcode ?? '';
      _descriptionController.text = product.description ?? '';
      _priceController.text = product.price.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  double _parsePrice(String rawText) {
    final normalized = rawText.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  void _showImageSourceDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<ProductDetailProvider>();

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(loc.takePictureOption),
              onTap: () {
                Navigator.of(sheetContext).pop();
                provider.pickImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(loc.chooseFromGalleryOption),
              onTap: () {
                Navigator.of(sheetContext).pop();
                provider.pickImageFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  List<_GalleryItem> _buildGalleryItems(ProductDetailProvider provider) {
    return <_GalleryItem>[
      ...provider.existingImages.map(
            (img) => _GalleryItem(
          path: img.imagePath,
          isNew: false,
          onDelete: () => provider.deleteExistingImage(img),
        ),
      ),
      ...provider.newImagePaths.asMap().entries.map(
            (entry) => _GalleryItem(
          path: entry.value,
          isNew: true,
          onDelete: () => provider.removeNewImage(entry.key),
        ),
      ),
    ];
  }

  void _openImageGallery(BuildContext context, {required int initialIndex}) {
    final provider = context.read<ProductDetailProvider>();
    final items = _buildGalleryItems(provider);
    if (items.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ProductImageGalleryPage(
          items: items,
          initialIndex: initialIndex.clamp(0, items.length - 1),
          canDelete: _isEditing,
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final loc = AppLocalizations.of(context)!;
    final provider = context.read<ProductDetailProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final success = await provider.saveProduct(
      name: _nameController.text.trim(),
      brand: _brandController.text.trim(),
      barcode: _barcodeController.text.trim(),
      description: _descriptionController.text.trim(),
      price: _parsePrice(_priceController.text),
    );

    if (!mounted) return;

    if (success) {
      _showSnackBar(messenger, loc.productSavedSuccess);
      navigator.pop();
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  Future<void> _deleteProduct() async {
    final productId = widget.productId;
    if (productId == null) return;

    final loc = AppLocalizations.of(context)!;
    final provider = context.read<ProductDetailProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.deleteProductTitle),
        content: Text(loc.deleteProductConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(loc.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(loc.deleteAction),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await provider.deleteProduct(productId);
    if (!mounted) return;

    if (success) {
      _showSnackBar(messenger, loc.productDeletedSuccess);
      navigator.pop();
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? prefixText,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        prefixText: prefixText,
        border: const OutlineInputBorder(),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildImageTile({
    required BuildContext context,
    required String imagePath,
    required int galleryIndex,
    required bool isNew,
    VoidCallback? onRemove,
  }) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: SizedBox(
        width: _imageTileSize,
        height: _imageTileSize,
        child: Stack(
          children: [
            Positioned.fill(
              child: Material(
                color: Colors.grey[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isNew
                        ? theme.colorScheme.primary.withValues(alpha: 0.5)
                        : Colors.grey.shade300,
                    width: isNew ? 1.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      _openImageGallery(context, initialIndex: galleryIndex),
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (isNew)
              Positioned(
                bottom: 6,
                left: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      loc.newImageBadge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            if (_isEditing && onRemove != null)
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.65),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(5),
                      child: Icon(Icons.close, size: 15, color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesSection(
      BuildContext context,
      ProductDetailProvider provider,
      ) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final existingCount = provider.existingImages.length;
    final hasAnyImage =
        existingCount > 0 || (_isEditing && provider.newImagePaths.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              loc.productImagesSection,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            if (hasAnyImage)
              Text(
                loc.tapToViewLabel,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (!_isEditing && !hasAnyImage)
          Container(
            height: _imageTileSize,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.grey[500],
                  size: 28,
                ),
                const SizedBox(height: 6),
                Text(
                  loc.noImagesAvailable,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: _imageTileSize,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (_isEditing)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Material(
                      color: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1.2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _showImageSourceDialog(context),
                        child: SizedBox(
                          width: _imageTileSize,
                          height: _imageTileSize,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                color: theme.colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                loc.addImageLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ...provider.existingImages.asMap().entries.map((entry) {
                  final index = entry.key;
                  final image = entry.value;
                  return _buildImageTile(
                    context: context,
                    imagePath: image.imagePath,
                    galleryIndex: index,
                    isNew: false,
                    onRemove: () => provider.deleteExistingImage(image),
                  );
                }),
                if (_isEditing)
                  ...provider.newImagePaths.asMap().entries.map((entry) {
                    final index = entry.key;
                    final path = entry.value;
                    return _buildImageTile(
                      context: context,
                      imagePath: path,
                      galleryIndex: existingCount + index,
                      isNew: true,
                      onRemove: () => provider.removeNewImage(index),
                    );
                  }),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final showEditFab = !_isEditing && widget.productId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productId == null
              ? loc.newProductTitle
              : loc.productDetailsTitle,
        ),
        actions: [
          Consumer<ProductDetailProvider>(
            builder: (context, provider, _) {
              final isBusy = provider.isLoading || provider.isSaving;
              if (provider.isSaving) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              if (_isEditing) {
                return IconButton(
                  icon: const Icon(Icons.check),
                  tooltip: loc.saveTooltip,
                  onPressed: isBusy ? null : _saveProduct,
                );
              }
              if (widget.productId != null) {
                return IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  tooltip: loc.deleteTooltip,
                  onPressed: isBusy ? null : _deleteProduct,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      floatingActionButton: showEditFab
          ? Consumer<ProductDetailProvider>(
        builder: (context, provider, _) {
          final isBusy = provider.isLoading || provider.isSaving;
          return FloatingActionButton(
            onPressed: isBusy
                ? null
                : () => setState(() => _isEditing = true),
            tooltip: loc.editProductTooltip,
            child: const Icon(Icons.edit),
          );
        },
      )
          : null,
      body: Consumer<ProductDetailProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, showEditFab ? 88 : 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (provider.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.red[950] : Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Colors.red[800]! : Colors.red[200]!,
                        ),
                      ),
                      child: Text(
                        provider.errorMessage!,
                        style: TextStyle(
                          color: isDark ? Colors.red[200] : Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildImagesSection(context, provider),
                  const SizedBox(height: 20),
                  _buildFormField(
                    controller: _nameController,
                    label: loc.productNameLabel,
                    icon: Icons.inventory_2,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? loc.pleaseEnterProductName
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _brandController,
                    label: loc.brandLabel,
                    icon: Icons.branding_watermark,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? loc.pleaseEnterBrand
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFormField(
                          controller: _priceController,
                          label: loc.priceLabel,
                          icon: Icons.attach_money,
                          prefixText: loc.pricePrefix,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return loc.pleaseEnterPrice;
                            }
                            final normalized =
                            value.trim().replaceAll(',', '.');
                            final parsed = double.tryParse(normalized);
                            if (parsed == null || parsed < 0) {
                              return loc.pleaseEnterValidPrice;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFormField(
                          controller: _barcodeController,
                          label: loc.barcodeLabel,
                          icon: Icons.qr_code,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return loc.pleaseEnterBarcode;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _descriptionController,
                    label: loc.descriptionOptionalLabel,
                    icon: Icons.description,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryItem {
  final String path;
  final bool isNew;
  final VoidCallback onDelete;

  const _GalleryItem({
    required this.path,
    required this.isNew,
    required this.onDelete,
  });
}

class _ProductImageGalleryPage extends StatefulWidget {
  final List<_GalleryItem> items;
  final int initialIndex;
  final bool canDelete;

  const _ProductImageGalleryPage({
    required this.items,
    required this.initialIndex,
    required this.canDelete,
  });

  @override
  State<_ProductImageGalleryPage> createState() =>
      _ProductImageGalleryPageState();
}

class _ProductImageGalleryPageState extends State<_ProductImageGalleryPage> {
  late final PageController _pageController;
  late List<_GalleryItem> _items;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _items = List<_GalleryItem>.from(widget.items);
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _deleteCurrent() {
    if (_items.isEmpty) return;
    final removed = _items[_currentIndex];
    removed.onDelete();

    setState(() {
      _items.removeAt(_currentIndex);
      if (_items.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      if (_currentIndex >= _items.length) {
        _currentIndex = _items.length - 1;
      }
    });

    if (_pageController.hasClients) {
      _pageController.jumpToPage(_currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${_items.length}'),
        actions: [
          if (widget.canDelete && _items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: loc.removeImageTooltip,
              onPressed: _deleteCurrent,
            ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _items.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final item = _items[index];
          return Center(
            child: InteractiveViewer(
              minScale: _ProductDetailPageState._minGalleryScale,
              maxScale: _ProductDetailPageState._maxGalleryScale,
              child: Image.file(
                File(item.path),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}