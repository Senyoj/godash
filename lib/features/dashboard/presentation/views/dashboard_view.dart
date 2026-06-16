import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/record_repository.dart';
import '../../domain/product_model.dart';
import '../../providers/product_provider.dart';
import '../widgets/product_grid_item.dart';
import '../widgets/product_list_item.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredProductsProvider);
    final totalCount = ref.watch(productListProvider).valueOrNull?.length ?? 0;

    return Column(
      children: [
        _DashboardHeader(totalCount: totalCount),
        Expanded(
          child: filteredAsync.when(
            data: (products) => _ProductList(products: products),
            loading: () => const _LoadingView(),
            error: (error, _) => _ErrorView(
              error: error,
              onRetry: () => ref.read(productListProvider.notifier).refresh(),
            ),
          ),
        ),
      ],
    );
  }
}


class _DashboardHeader extends ConsumerWidget {
  const _DashboardHeader({required this.totalCount});

  final int totalCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + AppSpacing.xl,
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        bottom: AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.brandYellow,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppSpacing.radiusXxl),
          bottomRight: Radius.circular(AppSpacing.radiusXxl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inventory',
                    style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black87,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$totalCount products catalogued',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.black54,
                    ),
                  ),
                ],
              ),
              _ExportButton(),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SearchBar(),
        ],
      ),
    );
  }
}

class _ExportButton extends ConsumerStatefulWidget {
  const _ExportButton();

  @override
  ConsumerState<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends ConsumerState<_ExportButton> {
  bool _isExporting = false;

  Future<void> _export(String format) async {
    Navigator.of(context).pop();
    setState(() => _isExporting = true);
    try {
      final result =
          await ref.read(recordRepositoryProvider).exportRecords(format);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${result.filename}');
      await file.writeAsBytes(result.bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Godash inventory export',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showExportSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: Text(
                  'Export Inventory',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black87,
                  ),
                ),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(Icons.table_rows_outlined,
                      color: AppColors.accentGreen),
                ),
                title: Text('Export as CSV',
                    style: GoogleFonts.outfit(
                        fontSize: 16, fontWeight: FontWeight.w500)),
                subtitle: Text('Comma-separated values',
                    style: GoogleFonts.outfit(
                        fontSize: 13, color: AppColors.black54)),
                onTap: () => _export('csv'),
              ),
              const Divider(
                  height: 1, indent: AppSpacing.xl, endIndent: AppSpacing.xl),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child:
                      const Icon(Icons.grid_on_outlined, color: Colors.green),
                ),
                title: Text('Export as Excel',
                    style: GoogleFonts.outfit(
                        fontSize: 16, fontWeight: FontWeight.w500)),
                subtitle: Text('Microsoft Excel workbook',
                    style: GoogleFonts.outfit(
                        fontSize: 13, color: AppColors.black54)),
                onTap: () => _export('excel'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isExporting ? null : _showExportSheet,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.exportButtonBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.brandYellowDark),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 2,
        ),
        child: _isExporting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.black87,
                ),
              )
            : Row(
                children: [
                  const Icon(Icons.file_upload_outlined,
                      color: AppColors.black87, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Export',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w500,
                      color: AppColors.black87,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SearchBar extends ConsumerWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(viewModeProvider);
    final isGrid = viewMode == ViewMode.grid;
    final query = ref.watch(searchQueryProvider);

    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: query.isEmpty
                    ? Colors.grey.shade200
                    : AppColors.accentTeal.withValues(alpha: .35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .05),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) =>
              ref.read(searchQueryProvider.notifier).state = value,
              cursorColor: AppColors.accentTeal,
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.black87,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 16),

                hintText: "Search products",
                hintStyle: GoogleFonts.outfit(
                  color: Colors.grey.shade500,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),

                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade600,
                    size: 24,
                  ),
                ),

                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                  splashRadius: 18,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                  ),
                  onPressed: () {
                    ref.read(searchQueryProvider.notifier).state = "";
                  },
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Material(
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.black12,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              ref.read(viewModeProvider.notifier).state =
              isGrid ? ViewMode.list : ViewMode.grid;
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  isGrid
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                  key: ValueKey(isGrid),
                  color: AppColors.accentTeal,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductList extends ConsumerWidget {
  const _ProductList({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final viewMode = ref.watch(viewModeProvider);

    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(productListProvider.notifier).refresh(),
        color: AppColors.accentGreen,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: AppSpacing.xxl),
          children: [
            Center(
              child: Text(
                query.isEmpty
                    ? 'No products catalogued yet.\nTap the scan button to start!'
                    : 'No results for "$query"',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(color: AppColors.black54, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    }

    if (viewMode == ViewMode.grid) {
      return RefreshIndicator(
        onRefresh: () => ref.read(productListProvider.notifier).refresh(),
        color: AppColors.accentGreen,
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.bottomNavHeight,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.lg,
            crossAxisSpacing: AppSpacing.lg,
            childAspectRatio: 0.85,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) =>
              ProductGridItem(product: products[index]),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(productListProvider.notifier).refresh(),
      color: AppColors.accentGreen,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: AppSpacing.lg,
          bottom: AppSpacing.bottomNavHeight,
        ),
        itemCount: products.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          color: Colors.grey[100],
          indent: AppSpacing.xl,
          endIndent: AppSpacing.xl,
        ),
        itemBuilder: (context, index) =>
            ProductListItem(product: products[index]),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.accentGreen),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red[300], size: 48),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Failed to load products',
              style: GoogleFonts.outfit(
                color: AppColors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error.toString(),
              style: GoogleFonts.outfit(color: AppColors.black54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
