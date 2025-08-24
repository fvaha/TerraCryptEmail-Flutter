import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/foundation.dart';
import 'screens/home_screen.dart';
import 'providers/email_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/contacts_provider.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database based on platform
  if (kIsWeb) {
    // Web platform
    databaseFactory = databaseFactoryFfiWeb;
  } else {
    // Desktop platforms (Windows, Linux, macOS)
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  await dotenv.load(fileName: ".env");
  runApp(const TerraCryptEmailApp());
}

class TerraCryptEmailApp extends StatelessWidget {
  const TerraCryptEmailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EmailProvider()),
        ChangeNotifierProvider(create: (_) => ContactsProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme_provider, child) {
          return MaterialApp(
            title: 'TerraCrypt Mail',
            theme: theme_provider.current_theme,
            home: const HomeScreen(),
            debugShowCheckedModeBanner: false,
            // Ensure proper app name for desktop platforms
            builder: (context, child) {
              // Set window title for desktop platforms
              if (Theme.of(context).platform == TargetPlatform.windows ||
                  Theme.of(context).platform == TargetPlatform.linux ||
                  Theme.of(context).platform == TargetPlatform.macOS) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  // This will be handled by platform-specific code
                });
              }
              return child!;
            },
          );
        },
      ),
    );
  }
} 