import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'Adminpenal/admin_notes_page.dart';
import 'Adminpenal/theme_notifier.dart';
import 'splashpage.dart';
import 'watchman_notes_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeNotifier>(
      builder: (context, themeNotifier, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: themeNotifier.currentTheme,
          home: SplashPage(),
          routes: {
            '/adminNotes': (context) => AdminNotesPage(),
            '/watchmanNotes': (context) => WatchmanNotesPage(),
          },
        );
      },
    );
  }
}
