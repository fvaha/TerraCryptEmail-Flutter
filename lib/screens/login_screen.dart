import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import '../utils/mail_config.dart';
import '../utils/mail_server_config.dart';
import '../widgets/liquid_glass_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form_key = GlobalKey<FormState>();
  final _username_controller = TextEditingController();
  final _password_controller = TextEditingController();
  
  bool _is_loading = false;
  bool _obscure_password = true;

  // Use environment configuration instead of hardcoded values
  String get _imap_server => EnvConfig.imap_server;
  int get _imap_port => EnvConfig.imap_port;
  String get _smtp_server => EnvConfig.smtp_server;
  int get _smtp_port => EnvConfig.smtp_port;
  String get _domain => EnvConfig.mail_domain;

  @override
  void initState() {
    super.initState();
    // Initialize environment configuration when screen is created
    _initialize_config();
  }

  Future<void> _initialize_config() async {
    try {
      print('=== CONFIG LOADED ===');
      print('Domain: $_domain');
      print('IMAP Server: $_imap_server');
      print('SMTP Server: $_smtp_server');
    } catch (e) {
      print('=== CONFIG LOADING ERROR ===');
      print('Error: $e');
    }
  }

  @override
  void dispose() {
    _username_controller.dispose();
    _password_controller.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form_key.currentState!.validate()) return;

    // Debug: Print current values
    print('=== DEBUG: CURRENT VALUES ===');
    print('Username: ${_username_controller.text}');
    print('Domain: $_domain');
    print('Domain length: ${_domain.length}');
    print('Domain empty: ${_domain.isEmpty}');

    // Validate username doesn't contain @ symbol
    if (_username_controller.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter only username without @ symbol'),
          backgroundColor: Colors.red, // Changed from AppTheme.error_color
        ),
      );
      return;
    }

    // Construct full email from username
    final full_email = '${_username_controller.text}@$_domain';
    print('Constructed email: $full_email');
    
    // Validate email format - check if domain is properly loaded
    if (_domain.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Domain configuration not loaded. Please restart the app.'),
          backgroundColor: Colors.red, // Changed from AppTheme.error_color
        ),
      );
      return;
    }
    
    if (!full_email.contains('@') || !full_email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid email format: $full_email'),
          backgroundColor: Colors.red, // Changed from AppTheme.error_color
        ),
      );
      return;
    }

    setState(() {
      _is_loading = true;
    });

    try {
      print('=== LOGIN PROCESS STARTED ===');
      print('Timestamp: ${DateTime.now()}');
      print('Username: ${_username_controller.text}');
      print('Full Email: $full_email');
      print('Domain: $_domain');
      print('IMAP Server: $_imap_server');
      print('IMAP Port: $_imap_port');
      print('SMTP Server: $_smtp_server');
      print('SMTP Port: $_smtp_port');
      print('Password length: ${_password_controller.text.length}');
      print('Password empty: ${_password_controller.text.isEmpty}');
      
      final auth_provider = Provider.of<AuthProvider>(context, listen: false);
      final email_provider = Provider.of<EmailProvider>(context, listen: false);

      print('=== CONNECTING TO EMAIL SERVICE ===');
      print('Connecting to email service with mail server configuration...');
      
      // Use mail server configuration for connection
      await email_provider.connect_with_default_config(
        full_email,
        _password_controller.text,
      );

      print('=== EMAIL SERVICE CONNECTION RESULT ===');
      print('Email service connected: ${email_provider.is_connected}');
      print('Email service error: ${email_provider.error_message}');

      // Verify connection was successful
      if (!email_provider.is_connected) {
        throw Exception('Failed to establish email connection');
      }

      print('=== AUTH PROVIDER LOGIN ===');
      print('Email service connected successfully, logging in to auth provider...');
      await auth_provider.login_manual(
        full_email,
        _password_controller.text,
        _imap_server,
        _imap_port,
        _smtp_server,
        _smtp_port,
      );
      
      print('=== LOGIN COMPLETED ===');
      print('Login completed successfully');
      print('Auth provider authenticated: ${auth_provider.is_authenticated}');
      print('Auth provider user email: ${auth_provider.user_email}');
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Login successful!'),
            backgroundColor: Colors.green, // Changed from AppTheme.success_color
          ),
        );
      }
    } catch (e) {
      print('=== LOGIN ERROR ===');
      print('Login error: $e');
      print('Error type: ${e.runtimeType}');
      print('Error toString: ${e.toString()}');
      print('Error runtimeType: ${e.runtimeType}');
      
      String error_message = 'Login failed';
      
      if (e.toString().contains('TimeoutException')) {
        error_message = 'Connection timeout. Please check your internet connection and try again.';
      } else if (e.toString().contains('Cannot reach mail server')) {
        error_message = 'Cannot reach mail server. Please check your internet connection.';
      } else if (e.toString().contains('SSL connection failed')) {
        error_message = 'SSL connection failed. This might be due to network restrictions or server issues.';
      } else if (e.toString().contains('SSL certificate validation failed')) {
        error_message = 'SSL certificate validation failed. Your server uses Let\'s Encrypt certificates. Please ensure your device trusts Let\'s Encrypt CA.';
      } else if (e.toString().contains('SSL connection required for terracrypt.cc')) {
        error_message = 'SSL connection required for terracrypt.cc. The server requires secure connections on ports 993 (IMAP) and 465 (SMTP).';
      } else if (e.toString().contains('Failed to establish email connection')) {
        error_message = 'Failed to establish email connection. Please try again.';
      } else if (e.toString().contains('authentication') || e.toString().contains('AUTHENTICATIONFAILED')) {
        error_message = 'Authentication failed. Please check your username and password. Make sure you are using the correct credentials for terracrypt.cc.';
      } else if (e.toString().contains('login')) {
        error_message = 'Login failed. Please verify your username and password.';
      } else {
        error_message = 'Login failed: $e';
      }
      
      print('Final error message: $error_message');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error_message),
            backgroundColor: Colors.red, // Changed from AppTheme.error_color
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      print('=== LOGIN PROCESS ENDED ===');
      print('Final loading state: $_is_loading');
      if (mounted) {
        setState(() {
          _is_loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Print configuration values when building
    print('=== BUILD: CONFIGURATION VALUES ===');
    print('Domain: $_domain');
    print('IMAP Server: $_imap_server');
    print('IMAP Port: $_imap_port');
    print('SMTP Server: $_smtp_server');
    print('SMTP Port: $_smtp_port');
    
    final screen_width = MediaQuery.of(context).size.width;
    final screen_height = MediaQuery.of(context).size.height;
    final is_mobile = screen_width <= 768;
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    final is_desktop = screen_width > 1024;
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/73d4ce36-c6dd-40af-bb1b-3242f61d7c91.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: is_mobile 
            ? _build_mobile_layout()
            : _build_desktop_layout(),
        ),
      ),
    );
  }

  Widget _build_mobile_layout() {
    final screen_height = MediaQuery.of(context).size.height;
    final is_mobile = true;
    
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: double.infinity,
            minHeight: screen_height * 0.5, // Reduced from 0.6
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08), // Changed from withValues(alpha: 0.08)
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15), // Changed from withValues(alpha: 0.15)
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15), // Changed from withValues(alpha: 0.15)
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: _build_login_form_content(is_mobile),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _build_desktop_layout() {
    final screen_width = MediaQuery.of(context).size.width;
    final screen_height = MediaQuery.of(context).size.height;
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    final is_desktop = screen_width > 1024;
    
    return Row(
      children: [
        // Left side - Login form
        Expanded(
          flex: is_desktop ? 1 : 2,
          child: Padding(
            padding: EdgeInsets.only(
              left: is_desktop ? 60 : 50, // Reduced from 80/60
              right: is_desktop ? 30 : 25, // Reduced from 40/30
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 30), // Reduced from 40
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: is_desktop ? 400 : 380, // Reduced from 450/400
                    minHeight: screen_height * 0.5, // Reduced from 0.6
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(is_desktop ? 40 : 36),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08), // Changed from withValues(alpha: 0.08)
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15), // Changed from withValues(alpha: 0.15)
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15), // Changed from withValues(alpha: 0.15)
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        child: _build_login_form_content(false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Right side - Empty space or future content
        if (is_desktop)
          Expanded(
            flex: 1,
            child: Container(),
          ),
      ],
    );
  }

  Widget _build_login_form_content(bool is_mobile) {
    final screen_width = MediaQuery.of(context).size.width;
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    final is_desktop = screen_width > 1024;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo and branding - clean and simple
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Plain black logo
              Image.asset(
                'assets/images/clean-logo-mail.png',
                height: 80,
                width: 80,
                color: Colors.black87,
              ),
              SizedBox(width: 16),
              // Shorter title to prevent overflow
              Text(
                'TerraCrypt',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: 40),
        
        // Login form - clean and simple
        Form(
          key: _form_key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Username field - liquid glass style matching the form
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.6), // Changed from withValues(alpha: 0.6)
                    width: 1,
                  ),
                ),
                child: TextFormField(
                  controller: _username_controller,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Username',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.7), // Changed from withValues(alpha: 0.7)
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                    errorStyle: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter username';
                    }
                    if (value.contains('@')) {
                      return 'Please enter only username (without @$_domain)';
                    }
                    return null;
                  },
                  onFieldSubmitted: (value) {
                    FocusScope.of(context).nextFocus();
                  },
                  autofocus: true,
                ),
              ),
              
              SizedBox(height: 20),
              
              // Password field - liquid glass style matching the form
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.6), // Changed from withValues(alpha: 0.6)
                    width: 1,
                  ),
                ),
                child: TextFormField(
                  controller: _password_controller,
                  obscureText: _obscure_password,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.7), // Changed from withValues(alpha: 0.7)
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure_password ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscure_password = !_obscure_password;
                        });
                      },
                    ),
                    errorStyle: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    return null;
                  },
                  onFieldSubmitted: (value) => _login(),
                ),
              ),
              
              SizedBox(height: 32),
              
              // Login button - glassmorphism style from example
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2), // Changed from withValues(alpha: 0.2)
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _is_loading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: _is_loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.black87,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
} 