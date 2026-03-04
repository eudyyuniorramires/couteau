import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AgeView extends StatefulWidget {
  const AgeView({super.key});

  @override
  State<AgeView> createState() => _AgeViewState();
}

class _AgeViewState extends State<AgeView> {
  final _controller = TextEditingController();
  int? _age;
  String? _name;
  bool _loading = false;
  String? _error;

  String _getCategory(int age) {
    if (age <= 30) return 'Joven';
    if (age <= 60) return 'Adulto';
    return 'Anciano';
  }

  String _getCategoryImage(int age) {
    if (age <= 30) {
      return 'https://cdn-icons-png.flaticon.com/512/3135/3135789.png';
    }
    if (age <= 60) {
      return 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png';
    }
    return 'https://cdn-icons-png.flaticon.com/512/4128/4128176.png';
  }

  Color _getCategoryColor(int age) {
    if (age <= 30) return Colors.green;
    if (age <= 60) return Colors.orange;
    return Colors.grey;
  }

  IconData _getCategoryIcon(int age) {
    if (age <= 30) return Icons.child_care;
    if (age <= 60) return Icons.person;
    return Icons.elderly;
  }

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _age = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://api.agify.io/?name=$name'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _age = data['age'];
          _name = data['name'];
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Predicción de Edad'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.cake, size: 80, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Ingresa un nombre para predecir la edad',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ej: Meelad',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
              onSubmitted: (_) => _predict(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _predict,
                icon: const Icon(Icons.search),
                label: Text(_loading ? 'Buscando...' : 'Predecir Edad'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_age != null) ...[
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(_age!).withAlpha(40),
                        _getCategoryColor(_age!).withAlpha(15),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(75),
                        child: Image.network(
                          _getCategoryImage(_age!),
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            _getCategoryIcon(_age!),
                            size: 120,
                            color: _getCategoryColor(_age!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _name ?? '',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(_age!),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'Edad: $_age años',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getCategoryIcon(_age!),
                            size: 32,
                            color: _getCategoryColor(_age!),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getCategory(_age!),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: _getCategoryColor(_age!),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
