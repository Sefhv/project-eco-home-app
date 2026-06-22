import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';

class ProductsScreen extends StatefulWidget {
  final VoidCallback? onProductCreated;
  const ProductsScreen({super.key, this.onProductCreated});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getUser();
    setState(() { _userRole = user?['role']; });
  }

  Future<void> _loadProducts() async {
    setState(() { _isLoading = true; });
    final products = await ProductService.getProducts();
    setState(() { _products = products; _isLoading = false; });
  }

  void _showCreateDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
              TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final result = await ProductService.createProduct(
                name: nameCtrl.text,
                price: double.tryParse(priceCtrl.text) ?? 0,
                description: descCtrl.text,
                stock: int.tryParse(stockCtrl.text) ?? 0,
              );
              Navigator.pop(ctx);
              if (result['success'] == true) {
                _loadProducts();
                widget.onProductCreated?.call();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Producto creado exitosamente')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result['message'] ?? 'Error')),
                );
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProducts,
              child: _products.isEmpty
                  ? const Center(child: Text('No hay productos'))
                  : ListView.builder(
                      itemCount: _products.length,
                      itemBuilder: (ctx, index) {
                        final product = _products[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green[100],
                              child: const Icon(Icons.eco, color: Colors.green),
                            ),
                            title: Text(product['name'] ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('\$${product['price']} · Stock: ${product['stock']}'),
                                if (product['creator_name'] != null)
                                  Text(
                                    'Creado por: ${product['creator_name']}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                  ),
                              ],
                            ),
                            trailing: product['available'] == true
                                ? const Chip(label: Text('Disponible', style: TextStyle(fontSize: 11)))
                                : const Chip(label: Text('Agotado', style: TextStyle(fontSize: 11))),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: _userRole == 'admin'
          ? FloatingActionButton(
              onPressed: _showCreateDialog,
              backgroundColor: Colors.green,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
