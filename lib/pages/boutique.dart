import 'package:flutter/material.dart';
import 'package:mall_app/entittie/product.dart';

import '../service/auth_service.dart';
import 'login.dart';

class BoutiquePage extends StatefulWidget {
  const BoutiquePage({Key? key}) : super(key: key);

  @override
  State<BoutiquePage> createState() => _BoutiquePageState();
}

class _BoutiquePageState extends State<BoutiquePage> {
  final List<Product> _products = List.generate(
    12,
    (i) => Product(
      id: 'p$i',
      name: [
        'Slim Shirt',
        'Casual Jacket',
        'Denim Jeans',
        'Summer Dress',
        'Knit Sweater',
        'Tailored Blazer',
        'Chino Pants',
        'Linen Shirt',
        'Pleated Skirt',
        'Leather Jacket',
        'Cargo Shorts',
        'Classic Tee'
      ][i % 12],
      category: ['Women', 'Men', 'Women', 'Women', 'Men', 'Men', 'Men', 'Men', 'Women', 'Women', 'Men', 'Women'][i % 12],
      price: 19.99 + i * 5,
      imageUrl: 'https://picsum.photos/seed/zara$i/400/600',
    ),
  );

  String _selectedCategory = 'All';
  String _search = '';

  List<Product> get _filteredProducts {
    return _products.where((p) {
      if (_selectedCategory != 'All' && p.category != _selectedCategory) return false;
      if (_search.isNotEmpty && !p.name.toLowerCase().contains(_search.toLowerCase())) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxis = width > 900 ? 4 : width > 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zara — Sousse Mall'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => showModalBottomSheet(context: context, builder: (_) => _buildProfileSheet(context)),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.signOut();
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Login()));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search clothes, e.g. "denim"',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = 'All';
                      _search = '';
                    });
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                )
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', 'Women', 'Men', 'Kids']
                    .map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _selectedCategory == c,
                          onSelected: (_) => setState(() => _selectedCategory = c),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: _filteredProducts.isEmpty
                  ? const Center(child: Text('No products match your filter.'))
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxis,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.62,
                      ),
                      itemCount: _filteredProducts.length,
                      itemBuilder: (context, idx) {
                        final p = _filteredProducts[idx];
                        return ProductCard(product: p);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.map),
                label: const Text('Return to Map'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  await AuthService.signOut();
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Login()));
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(product.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(product.imageUrl, height: 200, fit: BoxFit.cover),
                const SizedBox(height: 8),
                Text('${product.category} • ${product.price.toStringAsFixed(2)} DT'),
                const SizedBox(height: 8),
                const Text('This is a static demo product from the Zara collection.'),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ElevatedButton(onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} added to cart (demo)')));
              }, child: const Text('Add to cart')),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(product.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.image, size: 60))),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${product.price.toStringAsFixed(2)} DT', style: const TextStyle(color: Colors.green)),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} added to cart (demo)')));
                        },
                        icon: const Icon(Icons.add_shopping_cart),
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
