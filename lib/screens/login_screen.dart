import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import '../utils/theme.dart';
import '../widgets/logo_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _form_key = GlobalKey<FormState>();
  final _username_controller = TextEditingController();
  final _password_controller = TextEditingController();
  final _imap_server_controller = TextEditingController();
  final _imap_port_controller = TextEditingController();
  final _smtp_server_controller = TextEditingController();
  final _smtp_port_controller = TextEditingController();

  bool _is_loading = false;
  bool _show_advanced = false;
  bool _obscure_password = true;
  late AnimationController _animation_controller;
  late Animation<double> _fade_animation;
  late Animation<Offset> _slide_animation;

  @override
  void initState() {
    super.initState();
    _imap_server_controller.text = 'mail.terracrypt.cc';
    _imap_port_controller.text = '993';
    _smtp_server_controller.text = 'mail.terracrypt.cc';
    _smtp_port_controller.text = '465';
    
    _animation_controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fade_animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animation_controller,
      curve: Curves.easeInOut,
    ));
    
    _slide_animation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animation_controller,
      curve: Curves.easeOutCubic,
    ));
    
    _animation_controller.forward();
  }

  @override
  void dispose() {
    _username_controller.dispose();
    _password_controller.dispose();
    _imap_server_controller.dispose();
    _imap_port_controller.dispose();
    _smtp_server_controller.dispose();
    _smtp_port_controller.dispose();
    _animation_controller.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form_key.currentState!.validate()) return;

    setState(() {
      _is_loading = true;
    });

    try {
      final auth_provider = Provider.of<AuthProvider>(context, listen: false);
      final email_provider = Provider.of<EmailProvider>(context, listen: false);

      // Construct full email from username
      final email = '${_username_controller.text}@terracrypt.cc';

      await email_provider.connect_to_server(
        email,
        _password_controller.text,
        _imap_server_controller.text,
        int.parse(_imap_port_controller.text),
        _smtp_server_controller.text,
        int.parse(_smtp_port_controller.text),
      );

      await auth_provider.login(
        email,
        _password_controller.text,
        _imap_server_controller.text,
        int.parse(_imap_port_controller.text),
        _smtp_server_controller.text,
        int.parse(_smtp_port_controller.text),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
          backgroundColor: AppTheme.error_color,
        ),
      );
    } finally {
      setState(() {
        _is_loading = false;
      });
    }
  }

  Widget _build_animated_particle(int index) {
    return AnimatedBuilder(
      animation: _animation_controller,
      builder: (context, child) {
        final progress = (_animation_controller.value + index * 0.1) % 1.0;
        final size = MediaQuery.of(context).size;
        final x = (progress * size.width * 1.5) - (size.width * 0.25);
        final y = (progress * size.height * 0.8) + (index * 20.0);
        
        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: 0.3 * (1 - progress),
            child: Container(
              width: 4 + (index % 3) * 2,
              height: 4 + (index % 3) * 2,
              decoration: BoxDecoration(
                color: AppTheme.gold_primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: is_dark 
                ? [AppTheme.dark_background, AppTheme.dark_surface]
                : [AppTheme.light_background, AppTheme.light_surface],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles
            ...List.generate(20, (index) => _build_animated_particle(index)),
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: FadeTransition(
                    opacity: _fade_animation,
                    child: SlideTransition(
                      position: _slide_animation,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Form(
                              key: _form_key,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Logo
                                  const LogoWidget(size: 80),
                                  const SizedBox(height: 24),
                                  Text(
                                    'Welcome Back',
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sign in to your TerraCrypt Email account',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 32),
                                  TextFormField(
                                    controller: _username_controller,
                                    decoration: const InputDecoration(
                                      labelText: 'Username',
                                      prefixIcon: Icon(Icons.person),
                                      hintText: 'Enter your username',
                                    ),
                                    keyboardType: TextInputType.text,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your username';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _password_controller,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon: const Icon(Icons.lock),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscure_password ? Icons.visibility : Icons.visibility_off,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscure_password = !_obscure_password;
                                          });
                                        },
                                      ),
                                    ),
                                    obscureText: _obscure_password,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your password';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _show_advanced = !_show_advanced;
                                      });
                                    },
                                    child: Text(_show_advanced ? 'Hide Advanced' : 'Show Advanced'),
                                  ),
                                  if (_show_advanced) ...[
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _imap_server_controller,
                                      decoration: const InputDecoration(
                                        labelText: 'IMAP Server',
                                        prefixIcon: Icon(Icons.storage),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter IMAP server';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _imap_port_controller,
                                      decoration: const InputDecoration(
                                        labelText: 'IMAP Port',
                                        prefixIcon: Icon(Icons.numbers),
                                      ),
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter IMAP port';
                                        }
                                        if (int.tryParse(value) == null) {
                                          return 'Please enter a valid port number';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _smtp_server_controller,
                                      decoration: const InputDecoration(
                                        labelText: 'SMTP Server',
                                        prefixIcon: Icon(Icons.storage),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter SMTP server';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _smtp_port_controller,
                                      decoration: const InputDecoration(
                                        labelText: 'SMTP Port',
                                        prefixIcon: Icon(Icons.numbers),
                                      ),
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter SMTP port';
                                        }
                                        if (int.tryParse(value) == null) {
                                          return 'Please enter a valid port number';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _is_loading ? null : _login,
                                      child: _is_loading
                                          ? const CircularProgressIndicator(color: Colors.black)
                                          : const Text('Login'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 