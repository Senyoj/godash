import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../dashboard/data/record_repository.dart';
import '../../dashboard/domain/product_model.dart';
import '../../dashboard/providers/product_provider.dart';
import '../domain/process_response.dart';

class EditRecordScreen extends ConsumerStatefulWidget {
  const EditRecordScreen({
    super.key,
    this.response,
    this.product,
  }) : assert(response != null || product != null, 'Either response or product must be provided');

  final ProcessResponse? response;
  final Product? product;

  @override
  ConsumerState<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends ConsumerState<EditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _segmentCtrl;
  late final TextEditingController _manufacturerCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _packagingCtrl;
  late final TextEditingController _originCtrl;
  late final TextEditingController _promoCtrl;

  bool _isSaving = false;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.product ?? widget.response!.productDraft;
    _barcodeCtrl = TextEditingController(text: p.barcode);
    _categoryCtrl = TextEditingController(text: p.category);
    _segmentCtrl = TextEditingController(text: p.segment);
    _manufacturerCtrl = TextEditingController(text: p.manufacturer);
    _brandCtrl = TextEditingController(text: p.brand);
    _nameCtrl = TextEditingController(text: p.name);
    _weightCtrl = TextEditingController(text: p.weightAndUnit);
    _packagingCtrl = TextEditingController(text: p.packagingType);
    _originCtrl = TextEditingController(text: p.countryOfOrigin);
    _promoCtrl = TextEditingController(text: p.promoMessages);
  }

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    _categoryCtrl.dispose();
    _segmentCtrl.dispose();
    _manufacturerCtrl.dispose();
    _brandCtrl.dispose();
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _packagingCtrl.dispose();
    _originCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final baseProduct = widget.product ?? widget.response!.productDraft;
    final updatedProduct = baseProduct.copyWith(
      barcode: _barcodeCtrl.text,
      category: _categoryCtrl.text,
      segment: _segmentCtrl.text,
      manufacturer: _manufacturerCtrl.text,
      brand: _brandCtrl.text,
      name: _nameCtrl.text,
      weightAndUnit: _weightCtrl.text,
      packagingType: _packagingCtrl.text,
      countryOfOrigin: _originCtrl.text,
      promoMessages: _promoCtrl.text,
    );

    try {
      final repo = ref.read(recordRepositoryProvider);
      if (widget.product != null) {
        await repo.updateRecord(widget.product!.id, updatedProduct);
      } else {
        await repo.createRecord(updatedProduct);
      }
      
      if (mounted) {
        ref.read(productListProvider.notifier).refresh();
        if (widget.product != null) {
          context.pop();
        } else {
          context.go('/');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.product != null
                  ? 'Product updated successfully!'
                  : 'Record saved successfully!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrls = widget.product?.imageUrls ?? widget.response?.imageUrls ?? const [];
    final flags = widget.product?.flags ?? widget.response?.flags ?? const [];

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
        title: Text(
          widget.product != null ? 'Edit Product Details' : 'Review Extracted Data',
          style: GoogleFonts.outfit(
            color: AppColors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ImageCarousel(
                imageUrls: imageUrls,
                currentIndex: _currentImageIndex,
                onPageChanged: (i) => setState(() => _currentImageIndex = i),
              ),
              if (flags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                _FlagsSection(flags: flags),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Edit Record Fields',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black87,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildField('Product Name', _nameCtrl),
              _buildField('Barcode', _barcodeCtrl),
              _buildField('Category Type', _categoryCtrl),
              _buildField('Segment Type', _segmentCtrl),
              _buildField('Brand', _brandCtrl),
              _buildField('Manufacturer', _manufacturerCtrl),
              _buildField('Weight and Unit', _weightCtrl),
              _buildField('Packaging Type', _packagingCtrl),
              _buildField('Country of Origin', _originCtrl),
              _buildField('Promo Messages', _promoCtrl, maxLines: 4),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveRecord,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandYellow,
              disabledBackgroundColor: AppColors.exportButtonBg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.black87,
                    ),
                  )
                : Text(
                    widget.product != null ? 'Save Changes' : 'Save Record',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black87,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.black54,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.outfit(color: AppColors.black87),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.settingsSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(AppSpacing.lg),
            ),
          ),
        ],
      ),
    );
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
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.imageSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          ),
          child: imageUrls.isEmpty
              ? const Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 48,
                    color: AppColors.black12,
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  child: PageView.builder(
                    itemCount: imageUrls.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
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
                          size: 48,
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
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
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

class _FlagsSection extends StatelessWidget {
  const _FlagsSection({required this.flags});

  final List<String> flags;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.highlightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.brandYellowBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.brandAmber, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'AI Extraction Notes',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...flags.map((flag) => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: AppColors.brandAmber)),
                    Expanded(
                      child: Text(
                        flag,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: AppColors.brandAmber,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
