
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/products_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../data/product_api.dart';
import 'widgets/product_tile.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductsBloc(context.read<ProductApi>()),
      child: const SearchView(),
    );
  }
}

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Products'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear search',
                  onPressed: () {
                    _controller.clear();
                    context.read<ProductsBloc>().add(
                          const SearchCleared(),
                        );
                  },
                ),
              ),
              onSubmitted: (query) {
                context.read<ProductsBloc>().add(
                      SearchSubmitted(query),
                    );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductsBloc, SearchState>(
              builder: (context, state) {
                return switch (state) {
                  SearchIdle() => const Center(
                      child: Text('Enter a product name to search'),
                    ),
                  SearchLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  SearchEmpty(:final query) => Center(
                      child: Text('No products found for "$query"'),
                    ),
                  SearchError(:final message) => Center(
                      child: Text(message),
                    ),
                  SearchResults(:final products) => ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        return ProductTile(products[index]);
                      },
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
