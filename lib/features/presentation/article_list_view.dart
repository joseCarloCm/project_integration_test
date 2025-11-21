import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/cubit/article_cubit.dart';
import 'package:test_integration/injector.dart';

class ArticleListView extends StatelessWidget {
  const ArticleListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ArticleCubit(articleRepository: sl())..loadArticles(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: BlocBuilder<ArticleCubit, ArticleState>(
              builder: (context, state) {
                if (state.status == ArticleStatus.loadingArticles) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state.status == ArticleStatus.error) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          state.errorMessage,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<ArticleCubit>().loadArticles(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (state.articles.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No hay artículos registrados',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  key: const ValueKey('articles_list'),
                  padding: const EdgeInsets.all(8),
                  itemCount: state.articles.length,
                  itemBuilder: (context, index) {
                    final article = state.articles[index];
                    return Card(
                      key: ValueKey('article_item_${article.barcode}'),
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(
                            article.shortName.isNotEmpty
                                ? article.shortName
                                    .substring(0, 1)
                                    .toUpperCase()
                                : article.description
                                    .substring(0, 1)
                                    .toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          article.description,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Código: ${article.barcode}'),
                            if (article.shortName.isNotEmpty)
                              Text('Nombre corto: ${article.shortName}'),
                            if (article.alternateCode.isNotEmpty)
                              Text('Código alterno: ${article.alternateCode}'),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (article.isOpenPrice)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Precio Abierto',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ),
                                if (article.isOpenPrice &&
                                    article.priceIncludesIVA)
                                  const SizedBox(width: 4),
                                if (article.priceIncludesIVA)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Incluye IVA',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Text(
                          '\$${article.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
              key: const ValueKey('refresh_button'),
              onPressed: () => context.read<ArticleCubit>().loadArticles(),
              backgroundColor: Colors.blue,
              child: const Icon(Icons.refresh),
            ),
          );
        },
      ),
    );
  }
}
