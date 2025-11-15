import 'package:flutter/material.dart';

import '../service/auth_service.dart';
import 'boutique.dart';
import 'login.dart';

class MallMapCleanPage extends StatelessWidget {
  const MallMapCleanPage({Key? key}) : super(key: key);

  // Demo stores
  static final List<_Store> _stores = [
    _Store(id: 'zara', name: 'Zara', x: 0.22, y: 0.32, domain: 'zara.com'),
    _Store(id: 'hm', name: 'H&M', x: 0.62, y: 0.28, domain: 'hm.com'),
    _Store(id: 'nike', name: 'Nike', x: 0.45, y: 0.62, domain: 'nike.com'),
    _Store(id: 'mango', name: 'Mango', x: 0.78, y: 0.6, domain: 'mango.com'),
    _Store(id: 'uniqlo', name: 'Uniqlo', x: 0.35, y: 0.18, domain: 'uniqlo.com'),
    _Store(id: 'bershka', name: 'Bershka', x: 0.15, y: 0.7, domain: 'bershka.com'),
    _Store(id: 'pullbear', name: 'Pull&Bear', x: 0.6, y: 0.45, domain: 'pullandbear.com'),
    _Store(id: 'strad', name: 'Stradivarius', x: 0.85, y: 0.36, domain: 'stradivarius.com'),
    _Store(id: 'zara_home', name: 'Zara Home', x: 0.42, y: 0.82, domain: 'zarahome.com'),
    _Store(id: 'adidas', name: 'Adidas', x: 0.12, y: 0.24, domain: 'adidas.com'),
  ];

  void _onStoreTap(BuildContext context, _Store store) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BoutiquePage()));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Mall Map — Sousse Mall'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => _buildProfileSheet(context),
            ),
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
      body: Stack(
        children: [
          InteractiveViewer(
            panEnabled: true,
            scaleEnabled: true,
            minScale: 1.0,
            maxScale: 3.0,
            boundaryMargin: const EdgeInsets.all(400),
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=1600&q=60',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.grey[200]),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.02), Colors.black.withOpacity(0.06)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  ..._stores.map((s) {
                    final left = s.x * width;
                    final top = s.y * height;
                    return Positioned(
                      left: left - 32,
                      top: top - 32,
                      child: GestureDetector(
                        onTap: () => _onStoreTap(context, s),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 8)],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _LogoImage(domain: s.domain, fallback: s.name),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Material(
                              color: Colors.transparent,
                              child: TextButton(
                                onPressed: () => _onStoreTap(context, s),
                                child: Text(s.name, style: const TextStyle(color: Colors.white)),
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: _stores.map((s) => Expanded(child: _StoreTile(store: s, onTap: () => _onStoreTap(context, s)))).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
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
                // We're already on the map; just close the sheet.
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

class _Store {
  final String id;
  final String name;
  final double x;
  final double y;
  final String? domain;
  _Store({required this.id, required this.name, required this.x, required this.y, this.domain});
}

class _StoreTile extends StatelessWidget {
  final _Store store;
  final VoidCallback onTap;
  const _StoreTile({Key? key, required this.store, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(child: Text(store.name[0])),
            const SizedBox(height: 6),
            Text(store.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _LogoImage extends StatelessWidget {
  final String? domain;
  final String fallback;
  const _LogoImage({Key? key, this.domain, required this.fallback}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (domain != null && domain!.isNotEmpty) {
      final url = 'https://logo.clearbit.com/$domain?size=128';
      return Image.network(url, fit: BoxFit.contain, errorBuilder: (_, __, ___) => _fallbackWidget());
    }
    return _fallbackWidget();
  }

  Widget _fallbackWidget() {
    final initials = fallback.isNotEmpty ? fallback[0].toUpperCase() : '?';
    return Container(color: Colors.grey[100], child: Center(child: Text(initials, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20))));
  }
}
