import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _is_authenticated = false;
  String? _user_email;
  String? _user_name;
  String? _imap_server;
  int? _imap_port;
  String? _smtp_server;
  int? _smtp_port;

  bool get is_authenticated => _is_authenticated;
  String? get user_email => _user_email;
  String? get user_name => _user_name;
  String? get imap_server => _imap_server;
  int? get imap_port => _imap_port;
  String? get smtp_server => _smtp_server;
  int? get smtp_port => _smtp_port;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _is_authenticated = prefs.getBool('is_authenticated') ?? false;
    _user_email = prefs.getString('user_email');
    _user_name = prefs.getString('user_name');
    _imap_server = prefs.getString('imap_server');
    _imap_port = prefs.getInt('imap_port');
    _smtp_server = prefs.getString('smtp_server');
    _smtp_port = prefs.getInt('smtp_port');
    notifyListeners();
  }

  Future<void> login(String email, String password, String imap_server, int imap_port, String smtp_server, int smtp_port) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setBool('is_authenticated', true);
    await prefs.setString('user_email', email);
    await prefs.setString('user_name', email.split('@')[0]);
    await prefs.setString('imap_server', imap_server);
    await prefs.setInt('imap_port', imap_port);
    await prefs.setString('smtp_server', smtp_server);
    await prefs.setInt('smtp_port', smtp_port);

    _is_authenticated = true;
    _user_email = email;
    _user_name = email.split('@')[0];
    _imap_server = imap_server;
    _imap_port = imap_port;
    _smtp_server = smtp_server;
    _smtp_port = smtp_port;

    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.clear();

    _is_authenticated = false;
    _user_email = null;
    _user_name = null;
    _imap_server = null;
    _imap_port = null;
    _smtp_server = null;
    _smtp_port = null;

    notifyListeners();
  }
} 