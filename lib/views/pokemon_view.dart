import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class PokemonView extends StatefulWidget {
  const PokemonView({super.key});

  @override
  State<PokemonView> createState() => _PokemonViewState();
}

class _PokemonViewState extends State<PokemonView> {
  final _controller = TextEditingController();
  final _audioPlayer = AudioPlayer();
  Map<String, dynamic>? _pokemon;
  bool _loading = false;
  String? _error;

  Future<void> _search() async {
    final name = _controller.text.trim().toLowerCase();
    if (name.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _pokemon = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _pokemon = json.decode(response.body);
          _loading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _error = 'Pokémon no encontrado';
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error al obtener datos';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _loading = false;
      });
    }
  }

  Future<void> _playSound() async {
    if (_pokemon == null) return;
    final cries = _pokemon!['cries'];
    if (cries != null && cries['latest'] != null) {
      try {
        await _audioPlayer.play(UrlSource(cries['latest']));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo reproducir el sonido')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.network(
              'https://raw.githubusercontent.com/PokeAPI/media/master/logo/pokeapi_256.png',
              height: 60,
              errorBuilder: (_, __, ___) => const Icon(Icons.catching_pokemon, size: 60, color: Colors.red),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Nombre del Pokémon',
                hintText: 'Ej: pikachu',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.catching_pokemon),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _search,
                icon: const Icon(Icons.search),
                label: Text(_loading ? 'Buscando...' : 'Buscar Pokémon'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Column(
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16)),
                ],
              ),
            if (_pokemon != null) _buildPokemonCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonCard() {
    final name = _pokemon!['name'] as String;
    final id = _pokemon!['id'];
    final baseExp = _pokemon!['base_experience'];
    final sprites = _pokemon!['sprites'];
    final imageUrl = sprites['other']?['official-artwork']?['front_default'] ??
        sprites['front_default'] ??
        '';
    final abilities = (_pokemon!['abilities'] as List)
        .map((a) => a['ability']['name'] as String)
        .toList();
    final types = (_pokemon!['types'] as List)
        .map((t) => t['type']['name'] as String)
        .toList();
    final height = _pokemon!['height'];
    final weight = _pokemon!['weight'];

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade400, Colors.red.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                if (imageUrl.isNotEmpty)
                  Image.network(
                    imageUrl,
                    height: 200,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.catching_pokemon,
                      size: 200,
                      color: Colors.white,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  '${name[0].toUpperCase()}${name.substring(1)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '#$id',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: types
                      .map((t) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: _typeColor(t),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              t.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statItem('Exp. Base', '$baseExp'),
                    _statItem('Altura', '${(height / 10).toStringAsFixed(1)} m'),
                    _statItem('Peso', '${(weight / 10).toStringAsFixed(1)} kg'),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Habilidades:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: abilities
                      .map((a) => Chip(
                            label: Text(a),
                            backgroundColor: Colors.amber.shade100,
                            avatar: const Icon(Icons.star, size: 18, color: Colors.amber),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _playSound,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Escuchar Sonido'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }

  Color _typeColor(String type) {
    final Map<String, Color> colors = {
      'normal': Colors.grey,
      'fire': Colors.orange,
      'water': Colors.blue,
      'electric': Colors.amber,
      'grass': Colors.green,
      'ice': Colors.lightBlue,
      'fighting': Colors.brown,
      'poison': Colors.purple,
      'ground': Colors.brown.shade300,
      'flying': Colors.indigo.shade200,
      'psychic': Colors.pink,
      'bug': Colors.lightGreen,
      'rock': Colors.brown.shade700,
      'ghost': Colors.deepPurple,
      'dragon': Colors.indigo,
      'dark': Colors.grey.shade800,
      'steel': Colors.blueGrey,
      'fairy': Colors.pink.shade200,
    };
    return colors[type] ?? Colors.grey;
  }
}
