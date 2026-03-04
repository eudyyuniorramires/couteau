import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UniversitiesView extends StatefulWidget {
  const UniversitiesView({super.key});

  @override
  State<UniversitiesView> createState() => _UniversitiesViewState();
}

class _UniversitiesViewState extends State<UniversitiesView> {
  final _controller = TextEditingController();
  List<dynamic> _universities = [];
  bool _loading = false;
  String? _error;
  String? _searchedCountry;

  Future<void> _search() async {
    final country = _controller.text.trim();
    if (country.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _universities = [];
    });

    try {
      final encoded = Uri.encodeComponent(country);
      final response = await http.get(
        Uri.parse('http://universities.hipolabs.com/search?country=$encoded'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _universities = data is List ? data : [];
          _searchedCountry = country;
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

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
        title: const Text('Universidades'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.school, size: 60, color: Colors.green),
                const SizedBox(height: 12),
                const Text(
                  'Ingresa el nombre de un país (en inglés)',
                  style: TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: 'País',
                    hintText: 'Ej: Dominican Republic',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.public),
                  ),
                  onSubmitted: (_) => _search(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _search,
                    icon: const Icon(Icons.search),
                    label: Text(_loading ? 'Buscando...' : 'Buscar Universidades'),
                    style: ElevatedButton.styleFrom(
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
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (_searchedCountry != null && !_loading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Universidades en $_searchedCountry: ${_universities.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: _universities.length,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemBuilder: (context, index) {
                final uni = _universities[index];
                final name = uni['name'] ?? 'Sin nombre';
                final domains = (uni['domains'] as List?)?.join(', ') ?? 'N/A';
                final webPages = uni['web_pages'] as List? ?? [];
                final webUrl = webPages.isNotEmpty ? webPages[0] : null;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Icon(Icons.school, color: Colors.green.shade700),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Dominio: $domains'),
                        if (webUrl != null)
                          GestureDetector(
                            onTap: () => _openUrl(webUrl),
                            child: Text(
                              webUrl,
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                    trailing: webUrl != null
                        ? IconButton(
                            icon: const Icon(Icons.open_in_new, color: Colors.blue),
                            onPressed: () => _openUrl(webUrl),
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
