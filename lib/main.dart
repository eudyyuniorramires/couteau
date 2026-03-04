import 'package:flutter/material.dart';
import 'views/home_view.dart';
import 'views/gender_view.dart';
import 'views/age_view.dart';
import 'views/universities_view.dart';
import 'views/weather_view.dart';
import 'views/pokemon_view.dart';
import 'views/wordpress_view.dart';
import 'views/about_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Couteau',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const HomeView(),
      routes: {
        '/gender': (context) => const GenderView(),
        '/age': (context) => const AgeView(),
        '/universities': (context) => const UniversitiesView(),
        '/weather': (context) => const WeatherView(),
        '/pokemon': (context) => const PokemonView(),
        '/wordpress': (context) => const WordPressView(),
        '/about': (context) => const AboutView(),
      },
    );
  }
}
