import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_model.dart';

void main() => runApp(
      ChangeNotifierProvider(
        create: (_) => CartModel(),
        child: const MyApp(),
      ),
    );

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Shop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          scaffoldBackgroundColor: const Color(0xFFF1F4FF), // page background
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
          useMaterial3: true,
        ),
        home: const ProductsScreen(),
      );
}

const products = [
  Product('Book', 30, 'assets/images/book.png'),
  Product('Headphones', 80, 'assets/images/headphones.png'),
  Product('Pen', 5, 'assets/images/pen.png'),
  Product('Bag', 45, 'assets/images/bag.png'),
];

/// Product picture: fixed square, cropped to fill, rounded corners.
/// If the file is missing, shows an icon instead of crashing.
class ProductImage extends StatelessWidget {
  final String path;
  final double size;
  const ProductImage({super.key, required this.path, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: Colors.grey.shade300,
          child: const Icon(Icons.image_not_supported),
        ),
      ),
    );
  }
}

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartModel>().count;

    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      body: ListView(
        // extra bottom space so the centered Cart button never covers an item
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
        children: [
          for (final p in products)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ProductImage(path: p.image),
                title: Text(
                  p.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
                subtitle: Text('\$${p.price}'),
                trailing: ElevatedButton(
                  onPressed: () => context.read<CartModel>().add(p),
                  child: const Text('Add'),
                ),
              ),
            ),
        ],
      ),
      // Cart button in the middle (bottom centre)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ),
        icon: const Icon(Icons.shopping_cart),
        label: Text('Cart ($count)'),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();
    final hint = cart.discountHint;

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Column(
        children: [
          Expanded(
            child: cart.items.isEmpty
                ? const Center(
                    child: Text('Your cart is empty',
                        style: TextStyle(fontSize: 18)),
                  )
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final p in cart.items)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: ProductImage(path: p.image, size: 56),
                            title: Text(p.name),
                            subtitle: Text('\$${p.price}'),
                            // Task 3 (bonus): remove button + SnackBar
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                context.read<CartModel>().remove(p);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Removed')),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          // Summary: subtotal, discount, total
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black12)],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hint != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        hint,
                        style: TextStyle(color: Colors.indigo.shade400),
                      ),
                    ),
                  _SummaryRow(
                    label: 'Subtotal',
                    value: '\$${cart.subtotal.toStringAsFixed(2)}',
                  ),
                  if (cart.discountRate > 0)
                    _SummaryRow(
                      label:
                          'Discount (${(cart.discountRate * 100).round()}% off)',
                      value: '-\$${cart.discountAmount.toStringAsFixed(2)}',
                      color: Colors.green.shade700,
                    ),
                  const Divider(),
                  _SummaryRow(
                    label: 'Total',
                    value: '\$${cart.total.toStringAsFixed(2)}',
                    big: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool big;
  const _SummaryRow({
    required this.label,
    required this.value,
    this.color,
    this.big = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: big ? 22 : 16,
      fontWeight: big ? FontWeight.bold : FontWeight.normal,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
