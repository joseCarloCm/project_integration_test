import 'package:flutter/material.dart';
import 'package:test_integration/features/presentation/article_form_view.dart';
import 'package:test_integration/features/presentation/article_list_view.dart';

class ArticleMainView extends StatelessWidget {
  const ArticleMainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Artículos'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Regresar al login
              Navigator.of(context).pushReplacementNamed('/');
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              labelColor: Colors.blue,
              indicatorColor: Colors.blue,
              tabs: [
                Tab(
                  icon: Icon(Icons.add_circle_outline),
                  text: 'Crear Artículo',
                ),
                Tab(
                  icon: Icon(Icons.list),
                  text: 'Lista de Artículos',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Vista de crear artículo
                  _ArticleFormTab(),
                  // Vista de lista de artículos
                  _ArticleListTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget wrapper para el formulario sin AppBar
class _ArticleFormTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const ArticleFormView();
  }
}

// Widget wrapper para la lista sin AppBar
class _ArticleListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const ArticleListView();
  }
}
