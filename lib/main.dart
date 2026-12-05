import 'package:flutter/material.dart';
import 'package:tomathics_design_system/tomathics_design_system.dart';
import 'package:tomathics_mock_backend/tomathics_mock_backend.dart';

import 'src/app_router.dart';
import 'src/providers/app_state.dart';

void main() {
  runApp(const TomathicsApp());
}

class TomathicsApp extends StatefulWidget {
  const TomathicsApp({super.key});

  @override
  State<TomathicsApp> createState() => _TomathicsAppState();
}

class _TomathicsAppState extends State<TomathicsApp> {
  late final InMemoryTomathicsRepository _mockRepository;
  late final AppState _appState;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _mockRepository = InMemoryTomathicsRepository();
    _appState = AppState(repository: _mockRepository);
    _appState.initialize();
  }

  @override
  void dispose() {
    _mockRepository.dispose();
    _appState.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'Tomathics',
          debugShowCheckedModeBanner: false,
          theme: TomathicsTheme.light(),
          darkTheme: TomathicsTheme.dark(),
          themeMode: _themeMode,
          routerConfig: createRouter(_appState, _mockRepository, _toggleTheme, _themeMode),
        );
      },
    );
  }
}