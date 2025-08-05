import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import '../providers/contacts_provider.dart';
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
    _initialize_app();
  }

  Future<void> _initialize_app() async {
    final auth_provider = Provider.of<AuthProvider>(context, listen: false);
    await auth_provider.initialize();
    
    if (auth_provider.is_authenticated) {
      final email_provider = Provider.of<EmailProvider>(context, listen: false);
      final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
      
      await email_provider.connect_to_server(
        auth_provider.user_email!,
        '', // Password should be stored securely
        auth_provider.imap_server!,
        auth_provider.imap_port!,
        auth_provider.smtp_server!,
        auth_provider.smtp_port!,
      );
      
      await contacts_provider.load_contacts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth_provider, child) {
        if (auth_provider.is_authenticated) {
          return const MailboxScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
} 