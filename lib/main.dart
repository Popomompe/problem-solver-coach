import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/problem_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProblemStore();
  await store.load();
  runApp(ProblemSolverApp(store: store));
}

class ProblemSolverApp extends StatelessWidget {
  const ProblemSolverApp({super.key, required this.store});

  final ProblemStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Problem Solver Coach',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
