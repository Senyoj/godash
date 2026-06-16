import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/product_model.dart';
import '../providers/product_provider.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productListProvider).valueOrNull ?? [];
    final product = products.firstWhere(
      (p) => p.id == widget.product.id,
      orElse: () => widget.product,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_backspace, color: AppColors.black87),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: GoogleFonts.outfit(
                color: AppColors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              product.category,
              style: GoogleFonts.outfit(
                color: AppColors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<_MenuAction>(
            icon: const Icon(Icons.more_vert, color: AppColors.black87),
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            offset: const Offset(0, 50),
            onSelected: (action) {
              if (action == _MenuAction.edit) {
                context.push('/edit-record', extra: product);
              } else if (action == _MenuAction.delete) {
                _showDeleteSheet(context, product);
              }
            },
            itemBuilder: (_) => [
              _menuItem(
                value: _MenuAction.edit,
                icon: Icons.edit_outlined,
                label: 'Edit',
                iconColor: AppColors.black87,
                textColor: AppColors.black87,
              ),
              _menuItem(
                value: _MenuAction.delete,
                icon: Icons.delete_outline,
                label: 'Delete Product',
                iconColor: AppColors.white,
                textColor: AppColors.white,
                background: AppColors.danger,
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            _ImageCarousel(
              imageUrls: product.imageUrls,
              currentIndex: _currentImageIndex,
              onPageChanged: (i) => setState(() => _currentImageIndex = i),
            ),
            const SizedBox(height: AppSpacing.xl),
            _DetailsList(product: product),
          ],
        ),
      ),
    );
  }

  PopupMenuEntry<_MenuAction> _menuItem({
    required _MenuAction value,
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color textColor,
    Color? background,
  }) {
    return PopupMenuItem<_MenuAction>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: background != null
              ? BorderRadius.circular(AppSpacing.radiusMd)
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteSheet(BuildContext context, Product product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => _DeleteBottomSheet(
        productName: product.name,
        onConfirm: () => _deleteProduct(sheetContext, product.id),
        onCancel: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  Future<void> _deleteProduct(BuildContext sheetContext, String productId) async {
    Navigator.of(sheetContext).pop();
    try {
      await ref
          .read(productListProvider.notifier)
          .deleteProduct(productId);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }
}

class _ImageCarousel extends StatelessWidget {
  const _ImageCarousel({
    required this.imageUrls,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> imageUrls;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          height: 320,
          decoration: BoxDecoration(
            color: AppColors.imageSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          child: imageUrls.isEmpty
              ? const Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: AppColors.black12,
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  child: PageView.builder(
                    itemCount: imageUrls.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: CachedNetworkImage(
                        imageUrl: imageUrls[index],
                        fit: BoxFit.contain,
                        placeholder: (_, _) => const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.accentGreen,
                          ),
                        ),
                        errorWidget: (_, _, _) => const Icon(
                          Icons.image_not_supported_outlined,
                          size: 64,
                          color: AppColors.black12,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        if (imageUrls.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              imageUrls.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                width: currentIndex == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentIndex == i
                      ? AppColors.accentGreen
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailsList extends StatelessWidget {
  const _DetailsList({required this.product});

  final Product product;

  bool _isHighlighted(String fieldKey) =>
      product.flags.any((f) => f.toLowerCase().contains(fieldKey));

  @override
  Widget build(BuildContext context) {
    final fields = [
      ('Barcode', product.barcode, 'barcode'),
      ('Category', product.category, 'category_type'),
      ('Segment', product.segment, 'segment_type'),
      ('Manufacturer', product.manufacturer, 'manufacturer'),
      ('Brand', product.brand, 'brand'),
      ('Product Name', product.name, 'product_name'),
      ('Weight & Unit', product.weightAndUnit, 'weight_and_unit'),
      ('Packaging Type', product.packagingType, 'packaging_type'),
      ('Country of Origin', product.countryOfOrigin, 'country_of_origin'),
      ('Marketing Message', product.promoMessages, 'promo_messages'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (product.needsReview) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.danger, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Review Required',
                        style: GoogleFonts.outfit(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final flag in product.flags)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $flag',
                        style: GoogleFonts.outfit(
                            color: AppColors.black87, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          for (final (label, value, key) in fields) ...[
            _DetailTile(
              label: label,
              value: value,
              highlight: _isHighlighted(key),
            ),
            Divider(height: AppSpacing.lg, color: Colors.grey[100]),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: highlight
          ? BoxDecoration(
              color: AppColors.highlightSurface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.brandYellowBorder),
            )
          : null,
      padding: EdgeInsets.all(highlight ? AppSpacing.md : AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  color:
                      highlight ? AppColors.brandAmber : AppColors.black38,
                  fontSize: 12,
                  fontWeight:
                      highlight ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (highlight)
                const Icon(Icons.edit_note,
                    size: 16, color: AppColors.brandAmber),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value.isEmpty ? 'N/A' : value,
            style: GoogleFonts.outfit(
              color: AppColors.black87,
              fontSize: 16,
              fontWeight:
                  highlight ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteBottomSheet extends StatelessWidget {
  const _DeleteBottomSheet({
    required this.productName,
    required this.onConfirm,
    required this.onCancel,
  });

  final String productName;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Remove product?',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          RichText(
            text: TextSpan(
              style:
                  GoogleFonts.outfit(fontSize: 14, color: AppColors.black87),
              children: [
                const TextSpan(text: 'This will permanently remove '),
                TextSpan(
                  text: productName,
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                ),
                const TextSpan(text: ' from your inventory.'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.lg),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    side: const BorderSide(color: AppColors.black12),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.lg),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                  ),
                  child: Text(
                    'Delete',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

enum _MenuAction { edit, delete }
