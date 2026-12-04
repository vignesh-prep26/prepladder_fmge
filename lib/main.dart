import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'services/video_player_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  VideoPlayerRuntime.ensureInitialized();
  final appState = AppState();
  await appState.initialize();
  runApp(PrepLadderFmgeApp(appState: appState));
}

class PrepLadderFmgeApp extends StatelessWidget {
  const PrepLadderFmgeApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'PrepLadder FMGE',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: AppShell(appState: appState),
        );
      },
    );
  }
}
