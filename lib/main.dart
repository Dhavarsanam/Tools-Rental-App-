import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme.dart';
import 'data/app_state.dart';
import 'screens/splash_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  runApp(const ToolRentApp());
}

class ToolRentApp extends StatefulWidget {
  const ToolRentApp({super.key});
  @override
  State<ToolRentApp> createState() => _ToolRentAppState();
}

class _ToolRentAppState extends State<ToolRentApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.init();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        // Keyed by theme so the whole tree rebuilds and cross-fades on a switch.
        builder: (context, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: MaterialApp(
            key: ValueKey(C.light),
            title: 'ToolRent',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: const Gate(),
          ),
        ),
      ),
    );
  }
}
