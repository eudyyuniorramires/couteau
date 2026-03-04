import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      _MenuItem(
        icon: Icons.wc,
        title: 'Predicción de Género',
        subtitle: 'Predice el género por nombre',
        route: '/gender',
        color: Colors.purple,
      ),
      _MenuItem(
        icon: Icons.cake,
        title: 'Predicción de Edad',
        subtitle: 'Predice la edad por nombre',
        route: '/age',
        color: Colors.orange,
      ),
      _MenuItem(
        icon: Icons.school,
        title: 'Universidades',
        subtitle: 'Busca universidades por país',
        route: '/universities',
        color: Colors.green,
      ),
      _MenuItem(
        icon: Icons.cloud,
        title: 'Clima en RD',
        subtitle: 'Estado del clima actual',
        route: '/weather',
        color: Colors.lightBlue,
      ),
      _MenuItem(
        icon: Icons.catching_pokemon,
        title: 'Pokémon',
        subtitle: 'Busca info de un Pokémon',
        route: '/pokemon',
        color: Colors.red,
      ),
      _MenuItem(
        icon: Icons.newspaper,
        title: 'Noticias WordPress',
        subtitle: 'Últimas noticias de un sitio WP',
        route: '/wordpress',
        color: Colors.indigo,
      ),
      _MenuItem(
        icon: Icons.person,
        title: 'Acerca de',
        subtitle: 'Información del desarrollador',
        route: '/about',
        color: Colors.teal,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('🧰 Couteau - Caja de Herramientas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blueGrey.shade700,
                    Colors.blueGrey.shade300,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Image.network(
                    'https://cdn-icons-png.flaticon.com/512/2331/2331943.png',
                    height: 150,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.handyman,
                      size: 150,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Couteau',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Tu caja de herramientas multiusos',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.pushNamed(context, item.route),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: item.color.withAlpha(30),
                              child: Icon(item.icon, size: 32, color: item.color),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;

  _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.color,
  });
}
