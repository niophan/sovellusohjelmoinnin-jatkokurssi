import 'package:material_ui/material_ui.dart';
import "package:url_launcher/url_launcher.dart";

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
  bool showOnlyDiscount = false;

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

  Future<void> openWebsite() async {
    final url = Uri.parse('https://www.prisma.fi/');

    if (!await canLaunchUrl(url)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sivustoa ei voitu avata.')));
      return;
    }

    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sivuston avaaminen epäonnistui.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();

    final matchingProducts = _products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();

    final filteredProducts = showOnlyDiscount
        ? matchingProducts.where((product) => product.isDiscount).toList()
        : matchingProducts;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Näytä vain alennustuotteet'),
              const SizedBox(width: 10),
              Switch(
                value: showOnlyDiscount,
                onChanged: (bool value) {
                  setState(() {
                    showOnlyDiscount = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            DiscountCalculatorScreen(cartCount: _cartCount),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Alennuslaskuri'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: openWebsite,
                  icon: const Icon(Icons.web_outlined),
                  label: const Text('Avaa verkkosivusto'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          if (filteredProducts.isNotEmpty)
            ...filteredProducts.map(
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

class DiscountCalculatorScreen extends StatefulWidget {
  const DiscountCalculatorScreen({required this.cartCount, super.key});

  final int cartCount;

  @override
  State<DiscountCalculatorScreen> createState() =>
      _DiscountCalculatorScreenState();
}

class _DiscountCalculatorScreenState extends State<DiscountCalculatorScreen> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  double _finalPrice = 0;
  bool _hasError = false;

  @override
  void dispose() {
    _priceController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double _calculateDiscount(double price, double discount) {
    return price * ((100 - discount) / 100);
  }

  void _calculate() {
    final price = double.tryParse(_priceController.text.trim());
    if (price == null) {
      setState(() {
        _hasError = true;
      });
      return;
    }

    final discount =
        double.tryParse(_discountController.text.trim()) ??
        (DateTime.now().hour >= 21 ? 60 : 30);

    setState(() {
      _hasError = false;
      _finalPrice = _calculateDiscount(price, discount);
    });
  }

  void _clear() {
    setState(() {
      _priceController.clear();
      _discountController.clear();
      _finalPrice = 0;
      _hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canClear =
        _priceController.text.isNotEmpty ||
        _discountController.text.isNotEmpty ||
        _finalPrice != 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Alennuslaskuri')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Laske tuotteen alennettu hinta',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text('Ostoskorissa on tuotteita: ${widget.cartCount}'),
          const SizedBox(height: 16),
          TextField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Tuotteen hinta',
              hintText: 'Esim. 10.50',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) {
              setState(() {
                _hasError = false;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _discountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Alennusprosentti',
              hintText: 'Tyhjillä kentillä 30 % / 60 % yön jälkeen',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) {
              setState(() {
                _hasError = false;
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _priceController.text.isEmpty ? null : _calculate,
                  child: const Text('Laske'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: canClear ? _clear : null,
                  child: const Text('Tyhjennä'),
                ),
              ),
            ],
          ),
          if (_hasError) ...[
            const SizedBox(height: 16),
            const Text(
              'Anna kelvollinen tuotteen hinta.',
              style: TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Alennettu hinta: ${_finalPrice.toStringAsFixed(2)} €',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const Text(
            'Jos alennusprosentti jätetään tyhjäksi, käytetään 30 % '
            'ennen klo 21.00 ja 60 % klo 21.00 jälkeen.',
          ),
        ],
      ),
    );
  }
}
