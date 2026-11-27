import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_search_bar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/filter_bottom_sheet.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/filter_sort_bar.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/vendor_card.dart';
import 'package:nukkad_mart/consumer/features/search/data/search_repository.dart';
import 'package:nukkad_mart/consumer/features/search/presentation/providers/search_providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  String _typed = '';
  ProductFilter? _submitted;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _typed = value.trim();
        _submitted = null;
      });
    });
  }

  void _submit(String term) {
    final t = term.trim();
    if (t.isEmpty) return;
    _controller.value = TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
    _focus.unfocus();
    ref.read(recentSearchesProvider.notifier).add(t);
    setState(() {
      _typed = t;
      _submitted = ProductFilter(
        query: t,
        sort: _submitted?.sort ?? ProductSort.relevance,
      );
    });
  }

  void _clear() {
    setState(() {
      _typed = '';
      _submitted = null;
    });
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.screen),
          child: AppSearchBar(
            controller: _controller,
            focusNode: _focus,
            autofocus: true,
            onChanged: _onChanged,
            onSubmitted: _submit,
            onClear: _clear,
          ),
        ),
        toolbarHeight: 64,
      ),
      body: _submitted != null
          ? _Results(
              filter: _submitted!,
              onFilterChanged: (f) => setState(() => _submitted = f),
            )
          : _typed.isEmpty
          ? _Idle(onPick: _submit)
          : _Suggestions(query: _typed, onPick: _submit),
    );
  }
}

class _Idle extends ConsumerWidget {
  final ValueChanged<String> onPick;

  const _Idle({required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final popular = ref.watch(searchRepositoryProvider).popularSearches();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              const Expanded(
                child: Text('Recent searches', style: AppTextStyles.titleSmall),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clear(),
                child: const Text('Clear'),
              ),
            ],
          ),
          ...recent.map(
            (term) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.history_rounded, size: 20),
              title: Text(term, style: AppTextStyles.bodyLarge),
              trailing: const Icon(
                Icons.north_west_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              onTap: () => onPick(term),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const Text('Popular searches', style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: popular
              .map(
                (p) => ActionChip(
                  avatar: const Icon(
                    Icons.trending_up_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(p),
                  onPressed: () => onPick(p),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _Suggestions extends ConsumerWidget {
  final String query;
  final ValueChanged<String> onPick;

  const _Suggestions({required this.query, required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(searchSuggestionsProvider(query));
    final items = suggestions.value ?? const <String>[];

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.search_rounded, color: AppColors.primary),
          title: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Search for '),
                TextSpan(
                  text: '"$query"',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          onTap: () => onPick(query),
        ),
        const Divider(),
        ...items.map(
          (s) => ListTile(
            leading: const Icon(Icons.search_rounded, size: 20),
            title: Text(
              s,
              style: AppTextStyles.bodyLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(
              Icons.north_west_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
            onTap: () => onPick(s),
          ),
        ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  final ProductFilter filter;
  final ValueChanged<ProductFilter> onFilterChanged;

  const _Results({required this.filter, required this.onFilterChanged});

  Future<void> _openFilters(BuildContext context, WidgetRef ref) async {
    final categories = await ref.read(categoriesProvider.future);
    final vendors = await ref.read(vendorsProvider.future);
    if (!context.mounted) return;
    final result = await showProductFilterSheet(
      context,
      initial: filter,
      categories: categories,
      vendors: vendors,
    );
    if (result != null) onFilterChanged(result);
  }

  Future<void> _openSort(BuildContext context) async {
    final sort = await showProductSortSheet(context, filter.sort);
    if (sort != null) onFilterChanged(filter.copyWith(sort: sort));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(filter));

    return AsyncValueView<SearchResults>(
      value: results,
      onRetry: () => ref.invalidate(searchResultsProvider(filter)),
      data: (r) {
        if (r.isEmpty && filter.activeFilterCount == 0) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No results for "${filter.query}"',
            message: 'Check the spelling or try a more general word.',
            actionLabel: 'Back to home',
            onAction: () => context.pop(),
          );
        }
        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              Container(
                color: AppColors.surface,
                child: TabBar(
                  tabs: [
                    Tab(text: 'Products (${r.products.length})'),
                    Tab(text: 'Shops (${r.vendors.length})'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    Column(
                      children: [
                        Container(
                          color: AppColors.surface,
                          child: FilterSortBar(
                            resultCount: r.products.length,
                            activeFilters: filter.activeFilterCount,
                            sort: filter.sort,
                            onFilter: () => _openFilters(context, ref),
                            onSort: () => _openSort(context),
                          ),
                        ),
                        const Divider(),
                        Expanded(
                          child: r.products.isEmpty
                              ? const EmptyState(
                                  icon: Icons.inventory_2_outlined,
                                  title: 'No matching products',
                                  message: 'Try removing some filters.',
                                )
                              : CustomScrollView(
                                  slivers: [
                                    const SliverToBoxAdapter(
                                      child: SizedBox(height: AppSpacing.md),
                                    ),
                                    ProductSliverGrid(products: r.products),
                                    const SliverToBoxAdapter(
                                      child: SizedBox(height: AppSpacing.xxl),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                    r.vendors.isEmpty
                        ? const EmptyState(
                            icon: Icons.storefront_outlined,
                            title: 'No matching shops',
                            message:
                                'Try searching by shop name, category or city.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.screen),
                            itemCount: r.vendors.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.gridGap),
                            itemBuilder: (_, i) =>
                                VendorListTile(vendor: r.vendors[i]),
                          ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
