# TerraCrypt Email - Flutter Email Client

<<<<<<< HEAD
A comprehensive Flutter email client with IMAP/SMTP support, built with the enough_mail library.

## Features

- **Real Email Support**: Connects to actual mail servers via IMAP/SMTP
- **No Dummy Data**: All email operations use real mail server connections
- **Cross-Platform**: Works on Android, iOS, Windows, macOS, and Linux
- **Modern UI**: Glassmorphism design with responsive layout
- **Secure**: SSL/TLS encryption for all connections
- **Performance**: Efficient caching and connection management

## Configuration

### 1. Mail Server Setup

Edit `lib/utils/mail_config.dart` with your mail server details:

```dart
class MailConfig {
  // IMAP Server (for receiving emails)
  static const String imap_server = 'your-imap-server.com';  // Your IMAP server
  static const int imap_port = 993;                         // Your IMAP port
  static const bool imap_ssl = true;                        // Use SSL/TLS
  
  // SMTP Server (for sending emails)
  static const String smtp_server = 'your-smtp-server.com'; // Your SMTP server
  static const int smtp_port = 465;                         // Your SMTP port
  static const bool smtp_ssl = true;                        // Use SSL/TLS
  
  // Authentication
  static const String auth_method = 'LOGIN';                // Auth method
}
```

### 2. Common Mail Server Settings

#### Gmail
```dart
static const String imap_server = 'imap.gmail.com';
static const int imap_port = 993;
static const String smtp_server = 'smtp.gmail.com';
static const int smtp_port = 465;
```

#### Outlook/Hotmail
```dart
static const String imap_server = 'outlook.office365.com';
static const int imap_port = 993;
static const String smtp_server = 'smtp-mail.outlook.com';
static const int smtp_port = 587;
```

#### Yahoo
```dart
static const String imap_server = 'imap.mail.yahoo.com';
static const int imap_port = 993;
static const String smtp_server = 'smtp.mail.yahoo.com';
static const int smtp_port = 465;
```

## Usage

### 1. Build and Run

```bash
# Get dependencies
flutter pub get

# Run on your preferred platform
flutter run
```

### 2. Connect to Mail Server

1. Launch the app
2. Enter your email address and password
3. The app will automatically connect to your configured mail server
4. Start reading and sending emails

### 3. Platform Support

- **Native Platforms** (Android, iOS, Windows, macOS, Linux): Full IMAP/SMTP functionality
- **Web Platform**: Limited functionality (no IMAP/SMTP access due to browser restrictions)

## Architecture

### Core Components

- **EmailService**: Handles all IMAP/SMTP operations
- **EmailProvider**: State management for email operations
- **AuthProvider**: User authentication and session management
- **UI Components**: Modern, responsive email interface

### Key Features

- **Connection Management**: Automatic reconnection and health monitoring
- **Caching**: Efficient message caching for better performance
- **Error Handling**: Comprehensive error handling and user feedback
- **Performance Monitoring**: Built-in performance tracking and optimization

## Dependencies

- **enough_mail**: IMAP/SMTP email protocol implementation
- **provider**: State management
- **flutter_hooks**: UI state management
- **file_picker**: File attachment handling
- **shared_preferences**: Local storage

## Troubleshooting

### Connection Issues

1. **Check Server Settings**: Verify IMAP/SMTP server addresses and ports
2. **SSL/TLS**: Ensure SSL is enabled for secure connections
3. **Authentication**: Verify username/password and authentication method
4. **Firewall**: Check if your network allows the required ports

### Common Error Messages

- **"Connection timeout"**: Check server address and network connection
- **"Authentication failed"**: Verify username/password
- **"SSL/TLS error"**: Ensure SSL is enabled and port is correct

## Development

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
├── providers/                # State management
├── screens/                  # UI screens
├── services/                 # Business logic
├── utils/                    # Utilities and configuration
└── widgets/                  # Reusable UI components
```

### Adding New Features

1. **Email Operations**: Extend `EmailService` class
2. **UI Components**: Add new widgets in `widgets/` directory
3. **State Management**: Extend existing providers or create new ones

## License

This project is proprietary software. All rights reserved.

## Support

For support and questions, please contact the development team.
=======
A comprehensive Flutter email client with IMAP/SMTP support, styled like Outlook Mail for iOS.
>>>>>>> 169c8fec9003dc85171cd4e03d5660578be87585
