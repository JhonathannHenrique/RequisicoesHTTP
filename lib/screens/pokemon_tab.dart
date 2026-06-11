import 'package:flutter/material.dart';
import '../models/pokemon_model.dart';
import '../services/api_service.dart';
import '../theme/theme.dart';

class PokemonTab extends StatefulWidget {
  const PokemonTab({super.key});

  @override
  State<PokemonTab> createState() => _PokemonTabState();
}

class _PokemonTabState extends State<PokemonTab> {
  final _apiService = ApiService();
  final _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  PokemonModel? _pokemon;
  String? _errorMessage;

  Future<void> _searchPokemon() async {
    if (_searchController.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pokemon = null;
    });

    try {
      final p = await _apiService.fetchPokemon(_searchController.text);
      setState(() {
        _pokemon = p;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Color> _getTypeGradient(List<String> types) {
    if (types.isEmpty) {
      return [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
    }
    final primaryType = types.first.toLowerCase();
    switch (primaryType) {
      case 'grass':
        return [const Color(0xFF48D0B0), const Color(0xFF10B981)];
      case 'fire':
        return [const Color(0xFFFB6C6C), const Color(0xFFEF4444)];
      case 'water':
        return [const Color(0xFF76BDFE), const Color(0xFF3B82F6)];
      case 'electric':
        return [const Color(0xFFFFD86F), const Color(0xFFF59E0B)];
      case 'psychic':
        return [const Color(0xFFF366B9), const Color(0xFFEC4899)];
      case 'poison':
        return [const Color(0xFFA552CC), const Color(0xFF8B5CF6)];
      case 'ground':
        return [const Color(0xFFF4A261), const Color(0xFFE76F51)];
      case 'rock':
        return [const Color(0xFFBCAAA4), const Color(0xFF8D6E63)];
      case 'bug':
        return [const Color(0xFFAED581), const Color(0xFF7CB342)];
      case 'ghost':
        return [const Color(0xFF7E57C2), const Color(0xFF512DA8)];
      case 'dragon':
        return [const Color(0xFF7C4DFF), const Color(0xFF651FFF)];
      case 'ice':
        return [const Color(0xFF80DEEA), const Color(0xFF00ACC1)];
      case 'fighting':
        return [const Color(0xFFFF8A65), const Color(0xFFE64A19)];
      case 'fairy':
        return [const Color(0xFFF8BBD0), const Color(0xFFF48FB1)];
      default:
        return [const Color(0xFF94A3B8), const Color(0xFF475569)];
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  String _formatId(int id) {
    return '#${id.toString().padLeft(3, '0')}';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Explorador de Pokémon',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Digite o nome ou ID do Pokémon para consultar dados em tempo real da PokeAPI.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) => _searchPokemon(),
                    decoration: InputDecoration(
                      labelText: 'Nome ou ID do Pokémon',
                      hintText: 'Ex: pikachu, charizard ou 25',
                      prefixIcon: const Icon(Icons.catching_pokemon_outlined, color: AppTheme.primaryColor),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _searchPokemon,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppTheme.primaryColor),
                      SizedBox(height: 16),
                      Text(
                        'Conectando à PokeAPI...',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondaryColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.errorColor.withValues(alpha: 0.4)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            if (_pokemon != null) _buildPokemonCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonCard() {
    final pokemon = _pokemon!;
    final colors = _getTypeGradient(pokemon.types);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors[0].withValues(alpha: 0.8),
              colors[1].withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _capitalize(pokemon.name),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _formatId(pokemon.id),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  height: 180,
                  width: 180,
                  child: pokemon.imageUrl.isNotEmpty
                      ? Image.network(
                          pokemon.imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(color: Colors.white70),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.broken_image_outlined,
                              size: 80,
                              color: Colors.white60,
                            );
                          },
                        )
                      : const Icon(
                          Icons.help_outline,
                          size: 80,
                          color: Colors.white60,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: pokemon.types.map((type) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6.0),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Text(
                      _capitalize(type),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPhysicalStat(
                    icon: Icons.height,
                    label: 'Altura',
                    value: '${pokemon.height} m',
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  _buildPhysicalStat(
                    icon: Icons.scale_outlined,
                    label: 'Peso',
                    value: '${pokemon.weight} kg',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Estatísticas Base',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Divider(height: 20, color: Colors.white24),
              _buildStatBar(label: 'HP', value: pokemon.stats['hp'] ?? 0),
              _buildStatBar(label: 'Ataque', value: pokemon.stats['attack'] ?? 0),
              _buildStatBar(label: 'Defesa', value: pokemon.stats['defense'] ?? 0),
              _buildStatBar(label: 'Atq. Especial', value: pokemon.stats['special-attack'] ?? 0),
              _buildStatBar(label: 'Def. Especial', value: pokemon.stats['special-defense'] ?? 0),
              _buildStatBar(label: 'Velocidade', value: pokemon.stats['speed'] ?? 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhysicalStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.white70),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildStatBar({
    required String label,
    required int value,
  }) {
    const int maxStat = 255;
    final double percentage = (value / maxStat).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.black.withValues(alpha: 0.2),
              color: Colors.white.withValues(alpha: 0.85),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
