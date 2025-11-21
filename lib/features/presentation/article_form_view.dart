import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/cubit/article_cubit.dart';
import 'package:test_integration/injector.dart';

class ArticleFormView extends StatefulWidget {
  const ArticleFormView({super.key});

  @override
  State<ArticleFormView> createState() => _ArticleFormViewState();
}

class _ArticleFormViewState extends State<ArticleFormView> {
  final _formKey = GlobalKey<FormState>();
  final _barcodeController = TextEditingController();
  final _alternateCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _shortNameController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isOpenPrice = false;
  bool _priceIncludesIVA = false;

  @override
  void dispose() {
    _barcodeController.dispose();
    _alternateCodeController.dispose();
    _descriptionController.dispose();
    _shortNameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ArticleCubit(articleRepository: sl()),
      child: BlocConsumer<ArticleCubit, ArticleState>(
        listener: (context, state) {
          if (state.status == ArticleStatus.articleCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Artículo creado exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            // Limpiar formulario
            _formKey.currentState?.reset();
            _barcodeController.clear();
            _alternateCodeController.clear();
            _descriptionController.clear();
            _shortNameController.clear();
            _priceController.clear();
            setState(() {
              _isOpenPrice = false;
              _priceIncludesIVA = false;
            });
          } else if (state.status == ArticleStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Código de barras
                    TextFormField(
                      key: const ValueKey('barcode_field'),
                      controller: _barcodeController,
                      decoration: const InputDecoration(
                        labelText: 'Código de Barras',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El código de barras es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Código alterno
                    TextFormField(
                      key: const ValueKey('alternate_code_field'),
                      controller: _alternateCodeController,
                      decoration: const InputDecoration(
                        labelText: 'Código Alterno',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.code),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Descripción
                    TextFormField(
                      key: const ValueKey('description_field'),
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'La descripción es requerida';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Nombre corto
                    TextFormField(
                      key: const ValueKey('short_name_field'),
                      controller: _shortNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre Corto',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.short_text),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Precio
                    TextFormField(
                      key: const ValueKey('price_field'),
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Precio',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El precio es requerido';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price < 0) {
                          return 'Ingrese un precio válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Precio Abierto
                    CheckboxListTile(
                      key: const ValueKey('open_price_checkbox'),
                      title: const Text('Precio Abierto'),
                      value: _isOpenPrice,
                      onChanged: (value) {
                        setState(() {
                          _isOpenPrice = value ?? false;
                        });
                      },
                      secondary: const Icon(Icons.lock_open),
                    ),

                    // Precio Incluye IVA
                    CheckboxListTile(
                      key: const ValueKey('includes_iva_checkbox'),
                      title: const Text('Precio Incluye IVA'),
                      value: _priceIncludesIVA,
                      onChanged: (value) {
                        setState(() {
                          _priceIncludesIVA = value ?? false;
                        });
                      },
                      secondary: const Icon(Icons.receipt),
                    ),
                    const SizedBox(height: 24),

                    // Botón de crear
                    ElevatedButton(
                      key: const ValueKey('create_button'),
                      onPressed: state.status == ArticleStatus.creatingArticle
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                context.read<ArticleCubit>().createArticle(
                                      barcode: _barcodeController.text,
                                      alternateCode: _alternateCodeController.text,
                                      description: _descriptionController.text,
                                      shortName: _shortNameController.text,
                                      price: double.parse(_priceController.text),
                                      isOpenPrice: _isOpenPrice,
                                      priceIncludesIVA: _priceIncludesIVA,
                                    );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Colors.blue,
                      ),
                      child: state.status == ArticleStatus.creatingArticle
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Crear Artículo',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
