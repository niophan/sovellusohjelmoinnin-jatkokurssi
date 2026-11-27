import 'package:material_ui/material_ui.dart';

class Product {
  Product(this.id, this.name, this.category, this.price, this.isDiscount);

  final int id;
  final String name;
  final String category;
  final double price;
  final bool isDiscount;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Product Card',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lime),
      ),
      home: const ProductPage(),
    );
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  static final List<Product> _products = List.unmodifiable([
    Product(1, 'Maito', 'Ruoka', 1.99, false),
    Product(2, 'Leipä', 'Ruoka', 2.49, true),
    Product(3, 'Kanafilee', 'Ruoka', 8.99, true),
    Product(4, 'Banaanit', 'Ruoka', 1.79, false),
    Product(5, 'Appelsiinimehu', 'Juoma', 3.49, true),
    Product(6, 'Kahvi', 'Juoma', 6.49, true),
    Product(7, 'Astianpesuaine', 'Kotitalous', 3.29, false),
    Product(8, 'Pyykinpesuaine', 'Kotitalous', 8.99, false),
    Product(9, 'WC-paperi', 'Kotitalous', 7.49, true),
    Product(10, 'Shampoo', 'Hygienia', 4.89, false),
    Product(11, 'Hammastahna', 'Hygienia', 2.99, false),
    Product(12, 'LED-lamppu', 'Elektroniikka', 5.49, true),
  ]);

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _cartCount = 1;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final matchingProducts = _products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('S-Kioksi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 26),
            child: Center(child: Text('Ostoskorisi: $_cartCount')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Hae tuotetta',
              hintText: 'Kokeile "kahvi"',
              prefixIcon: Icon(Icons.search),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                      tooltip: 'Tyhjennä haku',
                    ),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 24),
          if (matchingProducts.isNotEmpty)
            ...matchingProducts.map(
              (product) => ProductCard(
                product: product,
                onAddToCart: () {
                  setState(() {
                    _cartCount++;
                  });
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No products match "$_searchQuery".',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onAddToCart,
    super.key,
  });

  final Product product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey(product.id),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (product.isDiscount)
                  const Chip(label: Text('Alennusmyynti')),
              ],
            ),
            Text(product.category),
            const SizedBox(height: 8),
            Text(
              '${product.price.toStringAsFixed(2)} €',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onAddToCart,
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Lisää Ostoskoriin'),
            ),
          ],
        ),
      ),
    );
  }
}
