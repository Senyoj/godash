import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../providers/capture_provider.dart';

class CaptureScreen extends ConsumerWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(captureProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    ref.listen<CaptureState>(captureProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });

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
          'Add Item',
          style: GoogleFonts.outfit(
            color: AppColors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.30,
              child: Row(
                children: [
                  Expanded(
                    child: _ImagePlaceholder(
                      title: 'Front View',
                      file: state.frontImage,
                      showHelperText: true,
                      onTap: () => _showPickerOptions(context, ref, 'front'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _ImagePlaceholder(
                            title: 'Back View',
                            file: state.backImage,
                            onTap: () => _showPickerOptions(context, ref, 'back'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Expanded(
                          child: _ImagePlaceholder(
                            title: 'Side View',
                            file: state.sideImage,
                            onTap: () => _showPickerOptions(context, ref, 'side'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xl + bottomPadding),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + bottomPadding,
        ),
        child: ElevatedButton(
          onPressed: state.hasAnyImage && !state.isProcessing
              ? () async {
                  final response =
                      await ref.read(captureProvider.notifier).process();
                  if (response != null && context.mounted) {
                    context.push('/edit-record', extra: response);
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandYellow,
            disabledBackgroundColor: AppColors.exportButtonBg,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
          child: state.isProcessing
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.black87,
                  ),
                )
              : Text(
                  'Process',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: state.hasAnyImage
                        ? AppColors.black87
                        : AppColors.black38,
                  ),
                ),
        ),
      ),
    );
  }

  void _showPickerOptions(BuildContext context, WidgetRef ref, String viewType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.black87),
                title: Text('Take Photo', style: GoogleFonts.outfit(fontSize: 16)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ref
                      .read(captureProvider.notifier)
                      .pickImage(viewType, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.black87),
                title: Text('Choose from Gallery', style: GoogleFonts.outfit(fontSize: 16)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ref
                      .read(captureProvider.notifier)
                      .pickImage(viewType, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({
    required this.title,
    required this.onTap,
    this.file,
    this.showHelperText = false,
  });

  final String title;
  final VoidCallback onTap;
  final File? file;
  final bool showHelperText;

  @override
  Widget build(BuildContext context) {
    if (file != null) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.thumbnailBorder),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Image.file(file!, fit: BoxFit.cover),
              ),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.settingsSurface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: Colors.grey[300]!,
          strokeWidth: 1.5,
          dashPattern: const [6, 4],
          radius: const Radius.circular(AppSpacing.radiusMd),
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.settingsSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppColors.black54,
                ),
              ),
              const Spacer(),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.exportButtonBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        color: AppColors.black87,
                      ),
                    ),
                    if (showHelperText) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Upload the picture of\nyour product',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
