import 'package:flutter/material.dart';
import '../theme/theme.dart';
import 'cep_tab.dart';
import 'pokemon_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.accentColor],
              ).createShader(bounds),
              child: const Icon(
                Icons.swap_horizontal_circle_outlined,
                size: 28,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text('HTTP API Explorer'),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.location_on_outlined),
              text: 'Consulta de CEP',
            ),
            Tab(
              icon: Icon(Icons.catching_pokemon),
              text: 'Pokédex Search',
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundColor,
              AppTheme.backgroundColor.withBlue(40),
            ],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: const [
            CepTab(),
            PokemonTab(),
          ],
        ),
      ),
    );
  }
}
