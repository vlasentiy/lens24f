import 'package:flutter/material.dart';
import 'package:lens24f_example/demo/demo_home_page.dart';
import 'package:lens24f_example/theme/demo_theme.dart';

/// Demo app bundled with the [lens24f] plugin.
class Lens24ExampleApp extends StatelessWidget {
  const Lens24ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lens24 example',
      theme: demoTheme(Brightness.light),
      darkTheme: demoTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const DemoHomePage(),
    );
  }
}
