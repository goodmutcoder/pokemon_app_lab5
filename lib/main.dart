import 'package:flutter/material.dart';
import 'screens/pokemon_list_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 5 - Advanced Pokemon',
      theme: ThemeData(useMaterial3: true),
      home: const PokemonListScreen(),
    );
  }
}
