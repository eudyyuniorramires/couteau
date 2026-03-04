import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GenderView extends StatefulWidget {
  const GenderView({super.key});

  @override
  State<GenderView> createState() => _GenderViewState();
}

class _GenderViewState extends State<GenderView> {
  final _controller = TextEditingController();
  String? _gender;
  double? _probability;
  String? _name;
  bool _loading = false;
  String? _error;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _gender = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://api.genderize.io/?name=$name'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _gender = data['gender'];
          _probability = (data['probability'] as num?)?.toDouble();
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
    final isMale = _gender == 'male';
    final bgColor = _gender != null
        ? (isMale ? Colors.blue.shade50 : Colors.pink.shade50)
        : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Predicción de Género'),
        backgroundColor: _gender != null
            ? (isMale ? Colors.blue : Colors.pink)
            : Theme.of(context).colorScheme.inversePrimary,
        foregroundColor: _gender != null ? Colors.white : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.wc, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Ingresa un nombre para predecir el género',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ej: Irma',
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
                label: Text(_loading ? 'Buscando...' : 'Predecir Género'),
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
            if (_gender != null) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: isMale ? Colors.blue.shade100 : Colors.pink.shade100,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isMale ? Colors.blue : Colors.pink).withAlpha(80),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      isMale ? Icons.male : Icons.female,
                      size: 100,
                      color: isMale ? Colors.blue.shade700 : Colors.pink.shade700,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _name ?? '',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isMale ? Colors.blue.shade800 : Colors.pink.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isMale ? 'Masculino' : 'Femenino',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: isMale ? Colors.blue.shade600 : Colors.pink.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Probabilidad: ${((_probability ?? 0) * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
