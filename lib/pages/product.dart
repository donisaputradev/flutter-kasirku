import 'dart:async';

import 'package:kasirku/components/components.dart';
import 'package:kasirku/pages/manage.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final searchController = TextEditingController();
  final scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().search('');
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<ProductProvider>().search(value);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    setState(() {});
    context.read<ProductProvider>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final products = productProvider.products;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Produk'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ManagePage()),
                    );
                  },
                  icon: const Icon(LucideIcons.plus),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: RegularFormInput(
                  controller: searchController,
                  hintText: 'Search by product name or SKU',
                  icon: const Icon(LucideIcons.search, size: 22),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(LucideIcons.x, size: 18),
                        )
                      : null,
                  onChanged: _onSearchChanged,
                ),
              ),
              Expanded(
                child: _buildBody(productProvider, products),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    ProductProvider provider,
    List products,
  ) {
    if (provider.isLoading && products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              RegularText(
                text: provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              OutlinedButton(
                onPressed: () => provider.loadProducts(refresh: true),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.loadProducts(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),
            Center(
              child: RegularText(
                text: 'Data tidak ditemukan.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadProducts(refresh: true),
      child: CustomScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 3 / 4,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final data = provider.products[index];
                  return CardProduct(
                    isProductPage: true,
                    data: data,
                  );
                },
                childCount: provider.products.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
              child: provider.isLoadingMore
                  ? const Center(
                      child: SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : provider.hasMore
                  ? Center(
                      child: TextButton(
                        onPressed: provider.loadMore,
                        child: const Text('Muat lebih banyak'),
                      ),
                    )
                  : SubtitleText(
                      text:
                          'Menampilkan ${provider.products.length} dari ${provider.totalItems} produk',
                      textAlign: TextAlign.center,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
