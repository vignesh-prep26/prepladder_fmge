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
        final seed = Color(appState.accentColorValue);
        return MaterialApp(
          title: 'PrepLadder FMGE',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(
            seedColor: seed,
            cardRadius: appState.cardRadius,
          ),
          darkTheme: AppTheme.dark(
            seedColor: seed,
            cardRadius: appState.cardRadius,
          ),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(appState.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AppShell(appState: appState),
        );
      },
    );
  }
}
