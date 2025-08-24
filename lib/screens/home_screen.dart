import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import 'login_screen.dart';
import 'mailbox_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize_app();
    });
  }

  Future<void> _initialize_app() async {
    print('HomeScreen: Initializing app...');
    final auth_provider = Provider.of<AuthProvider>(context, listen: false);
    await auth_provider.initialize();
    print('HomeScreen: App initialization completed');
    
    // No auto-connection - user must manually log in each time
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth_provider, child) {
        print('HomeScreen: Auth state changed, is_authenticated: ${auth_provider.is_authenticated}');
        
        if (auth_provider.is_authenticated) {
          print('HomeScreen: User is authenticated, showing MailboxScreen');
          return Consumer<EmailProvider>(
            builder: (context, email_provider, child) {
              print('HomeScreen: EmailProvider state, is_connected: ${email_provider.is_connected}');
              
              // Listen for logout events and cleanup email service
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!auth_provider.is_authenticated && email_provider.is_connected) {
                  print('HomeScreen: User logged out, disconnecting email service');
                  email_provider.disconnect();
                }
              });
              
              return const MailboxScreen();
            },
          );
        } else {
          print('HomeScreen: User is not authenticated, showing LoginScreen');
          return const LoginScreen();
        }
      },
    );
  }
} 