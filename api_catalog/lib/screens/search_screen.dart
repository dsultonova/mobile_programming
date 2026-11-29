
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
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Search Products'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (query) {
                  context
                      .read<ProductsBloc>()
                      .add(SearchQueryChanged(query));
                },
              ),
            ),
            Expanded(
              child: BlocBuilder<ProductsBloc, SearchState>(
                builder: (context, state) {
                  return switch (state) {
                    SearchInitial() => const Center(
                        child: Text('Enter a product name to search'),
                      ),
                    SearchLoading() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    SearchEmpty() => const Center(
                        child: Text('No products found'),
                      ),
                    SearchError(:final message) => Center(
                        child: Text(message),
                      ),
                    SearchLoaded(:final products) => ListView.builder(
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
      ),
    );
  }
}
