
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../cubit/details_state.dart';
import '../data/product_api.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({
    super.key,
    required this.productId,
  });

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DetailsCubit(context.read<ProductApi>())..load(productId),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Product Details'),
        ),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) {
            return switch (state) {
              DetailsLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
              DetailsError(:final message) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          context.read<DetailsCubit>().load(productId);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              DetailsLoaded(:final product) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SizedBox(
                      height: 220,
                      child: PageView(
                        children: product.images
                            .map(
                              (image) => Image.network(
                                image,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image_not_supported),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(product.description),
                    const SizedBox(height: 12),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('Rating: ★ ${product.rating}'),
                    if (product.brand != null)
                      Text('Brand: ${product.brand}'),
                    const Divider(height: 32),
                    Text(
                      'Dimensions',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('Width: ${product.dimensions.width}'),
                    Text('Height: ${product.dimensions.height}'),
                    Text('Depth: ${product.dimensions.depth}'),
                    const Divider(height: 32),
                    Text(
                      'Customer Reviews',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    ...product.reviews.map(
                      (review) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(review.reviewerName),
                        subtitle: Text(
                          '${review.comment}\n${review.date}',
                        ),
                        trailing: Text('★ ${review.rating}'),
                      ),
                    ),
                  ],
                ),
            };
          },
        ),
      ),
    );
  }
}
