// Mail Server Configuration
// Edit this file with your mail server details

class MailConfig {
  // Your mail server configuration
  // Replace these values with your actual mail server details
  
  // IMAP Server (for receiving emails)
  static const String imap_server = 'mail.terracrypt.cc';  // Your IMAP server
  static const int imap_port = 993;                        // Your IMAP port (usually 993 for SSL)
  static const bool imap_ssl = true;                       // Use SSL/TLS (recommended)
  
  // SMTP Server (for sending emails)
  static const String smtp_server = 'mail.terracrypt.cc';  // Your SMTP server
  static const int smtp_port = 465;                        // Your SMTP port (usually 465 for SSL)
  static const bool smtp_ssl = true;                       // Use SSL/TLS (recommended)
  
  // Alternative SMTP configuration for better compatibility
  static const String smtp_server_alt = 'mail.terracrypt.cc';  // Alternative SMTP server
  static const int smtp_port_alt = 587;                        // Alternative SMTP port (587 for STARTTLS)
  static const bool smtp_use_alt = true;                       // Set to true to use port 587 instead of 465
  
  // Authentication
  static const String auth_method = 'LOGIN';               // Authentication method (LOGIN, PLAIN, etc.)
  
  // Connection settings
  static const int connection_timeout = 30;                // Connection timeout in seconds
  static const int login_timeout = 20;                     // Login timeout in seconds
  
  // Debug mode (set to true for troubleshooting)
  static const bool debug_mode = false;
  
  // Mail domain
  static const String mail_domain = 'terracrypt.cc';
  
  // Default mailbox
  static const String default_mailbox = 'INBOX';
  
  // Get configuration summary
  static String getSummary() {
    return '''
Mail Server Configuration:
IMAP: $imap_server:$imap_port (SSL: $imap_ssl)
SMTP: $smtp_server:$smtp_port (SSL: $smtp_ssl)
SMTP Alt: $smtp_server_alt:$smtp_port_alt (STARTTLS) - Use: $smtp_use_alt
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
  
  // Get folder priority order for display
  static List<String> get_folder_priority_order() {
    return [
      'INBOX',
      'Sent',
      'Drafts',
      'Trash',
      'Junk',
      'Archive',
      'Spam',
    ];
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
}
