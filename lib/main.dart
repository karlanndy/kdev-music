import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'themes/theme_controller.dart';
import 'ui/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const KDevMusicApp());
}

class KDevMusicApp extends StatelessWidget {
  const KDevMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'K-DEV Music',
          debugShowCheckedModeBanner: false,
          theme: controller.tokens.toThemeData(),
          home: const SplashScreen(),
        );
      },
    );
  }
}
