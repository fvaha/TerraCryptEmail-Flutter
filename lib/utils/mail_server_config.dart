// Mail Server Configuration
// This file provides environment-based configuration for mail servers

class EnvConfig {
  // Standard mailboxes that are commonly available
  static const List<String> standard_mailboxes = [
    'INBOX',
    'Sent',
    'Drafts',
    'Trash',
    'Junk',
    'Archive',
    'Spam',
  ];

  // Default mailbox
  static const String default_mailbox = 'INBOX';

  // Mail domain
  static const String mail_domain = 'terracrypt.cc';

  // IMAP Server configuration
  static const String imap_server = 'mail.terracrypt.cc';
  static const int imap_port = 993;
  static const bool imap_ssl = true;

  // SMTP Server configuration
  static const String smtp_server = 'mail.terracrypt.cc';
  static const int smtp_port = 465;
  static const bool smtp_ssl = true;

  // Authentication method
  static const String auth_method = 'LOGIN';

  // Connection settings
  static const int connection_timeout = 30;
  static const int login_timeout = 20;

  // Debug mode
  static const bool debug_mode = false;

  // Get folder priority order for display
  static List<String> get_folder_priority_order() {
    return standard_mailboxes;
  }

  // Normalize folder names for consistent display
  static String normalize_folder_name(String folder_name) {
    // Remove common prefixes and normalize
    String normalized = folder_name;
    
    // Remove common IMAP prefixes
    if (normalized.startsWith('INBOX.')) {
      normalized = normalized.substring(6);
    }
    
    // Capitalize first letter and handle special cases
    if (normalized.isNotEmpty) {
      normalized = normalized[0].toUpperCase() + normalized.substring(1).toLowerCase();
    }
    
    // Handle common folder names
    switch (normalized.toLowerCase()) {
      case 'inbox':
        return 'INBOX';
      case 'sent':
        return 'Sent';
      case 'drafts':
        return 'Drafts';
      case 'trash':
        return 'Trash';
      case 'junk':
        return 'Junk';
      case 'spam':
        return 'Junk';
      case 'archive':
        return 'Archive';
      default:
        return normalized;
    }
  }

  // Get configuration summary
  static String getSummary() {
    return '''
Mail Server Configuration:
IMAP: $imap_server:$imap_port (SSL: $imap_ssl)
SMTP: $smtp_server:$smtp_port (SSL: $smtp_ssl)
Auth: $auth_method
Timeout: ${connection_timeout}s
Debug: $debug_mode
''';
  }

  // Validate configuration
  static bool isValid() {
    return imap_server.isNotEmpty &&
           smtp_server.isNotEmpty &&
           imap_port > 0 &&
           smtp_port > 0;
  }
}
