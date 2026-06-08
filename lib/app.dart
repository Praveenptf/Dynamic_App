import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'data/todo_controller.dart';
import 'data/todo_repository.dart';
import 'theme/theme_controller.dart';
import 'ui/home_page.dart';

class ThemeAppRoot extends StatelessWidget {
  const ThemeAppRoot({super.key, required this.box});

  final Box box;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(
          create: (_) => TodoController(TodoRepository(box)),
        ),
      ],
      child: const ThemeApp(),
    );
  }
}

class ThemeApp extends StatelessWidget {
  const ThemeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Theming and Sync',
      themeMode: theme.mode,
      theme: theme.lightTheme,
      darkTheme: theme.darkTheme,
      home: const HomePage(),
    );
  }
}
