import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'screens/game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize game provider
  final gameProvider = GameProvider();
  await gameProvider.initialize();

  runApp(
    ChangeNotifierProvider<GameProvider>.value(
      value: gameProvider,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '2048 Game',
    theme: ThemeData(
      primarySwatch: Colors.blue,
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    themeMode: ThemeMode.light,
    home: const GameScreen(),
    debugShowCheckedModeBanner: false,
  );
}
