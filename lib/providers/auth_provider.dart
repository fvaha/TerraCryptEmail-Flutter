import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _is_authenticated = false;
  String? _user_email;
  String? _user_password;
  String? _user_name;
  String? _imap_server;
  int? _imap_port;
  String? _smtp_server;
  int? _smtp_port;
  bool _use_auto_discovery = true;

  bool get is_authenticated => _is_authenticated;
  String? get user_email => _user_email;
  String? get user_password => _user_password;
  String? get user_name => _user_name;
  String? get imap_server => _imap_server;
  int? get imap_port => _imap_port;
  String? get smtp_server => _smtp_server;
  int? get smtp_port => _smtp_port;
  bool get use_auto_discovery => _use_auto_discovery;

  Future<void> initialize() async {
    // Remove auto-login functionality - always start with no authentication
    _is_authenticated = false;
    _user_email = null;
    _user_password = null;
    _user_name = null;
    _imap_server = null;
    _imap_port = null;
    _smtp_server = null;
    _smtp_port = null;
    _use_auto_discovery = true;
    notifyListeners();
  }

  Future<void> login_with_discovery(String email, String password) async {
    // Store credentials temporarily for current session only
    _is_authenticated = true;
    _user_email = email;
    _user_password = password;
    _user_name = email.contains('@') ? email.split('@')[0] : email;
    _use_auto_discovery = true;
    
    // Clear manual server settings since we're using auto-discovery
    _imap_server = null;
    _imap_port = null;
    _smtp_server = null;
    _smtp_port = null;

    notifyListeners();
  }

  Future<void> login_manual(String email, String password, String imap_server, int imap_port, String smtp_server, int smtp_port) async {
    print('=== AUTH PROVIDER: MANUAL LOGIN STARTED ===');
    print('Timestamp: ${DateTime.now()}');
    print('AuthProvider: Starting manual login...');
    print('AuthProvider: Email: $email');
    print('AuthProvider: IMAP Server: $imap_server:$imap_port');
    print('AuthProvider: SMTP Server: $smtp_server:$smtp_port');
    print('Password length: ${password.length}');
    print('Password empty: ${password.isEmpty}');
    
    // Store credentials temporarily for current session only
    _is_authenticated = true;
    _user_email = email;
    _user_password = password;
    _user_name = email.contains('@') ? email.split('@')[0] : email;
    _use_auto_discovery = false;
    _imap_server = imap_server;
    _imap_port = imap_port;
    _smtp_server = smtp_server;
    _smtp_port = smtp_port;

    print('=== AUTH PROVIDER: CREDENTIALS STORED ===');
    print('AuthProvider: Login completed, user_email: $_user_email, user_name: $_user_name');
    print('AuthProvider: is_authenticated: $_is_authenticated');
    print('AuthProvider: use_auto_discovery: $_use_auto_discovery');
    print('AuthProvider: imap_server: $_imap_server:$_imap_port');
    print('AuthProvider: smtp_server: $_smtp_server:$_smtp_port');
    
    notifyListeners();
    
    print('=== AUTH PROVIDER: MANUAL LOGIN COMPLETED ===');
  }

  Future<void> logout() async {
    // Clear all session data
    _is_authenticated = false;
    _user_email = null;
    _user_password = null;
    _user_name = null;
    _imap_server = null;
    _imap_port = null;
    _smtp_server = null;
    _smtp_port = null;
    _use_auto_discovery = true;

    notifyListeners();
  }

  void set_auto_discovery(bool use_auto_discovery) {
    _use_auto_discovery = use_auto_discovery;
    notifyListeners();
  }
} 