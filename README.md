# TerraCrypt Email

A comprehensive Flutter email client with IMAP/SMTP support, styled like Outlook Mail for iOS.

## Features

### Core Email Functionality
- **IMAP/SMTP Support**: Full email protocol support using `enough_mail`
- **Message Management**: Send, receive, reply, forward emails
- **Rich Text Editor**: WYSIWYG email composition with HTML support
- **Attachments**: File selection and sending capabilities

### User Interface
- **Outlook-like Design**: Modern UI inspired by Outlook Mail for iOS
- **Swipe Gestures**: 
  - Swipe right to left: Delete mail
  - Swipe left to right: Mark as read/unread
- **Folder Navigation**: Inbox, Sent, Drafts, Trash, Junk folders
- **Search**: Full-text search across messages

### Advanced Features
- **Contact Management**: Add, edit, delete contacts with SQLite storage
- **CC/BCC Support**: Multiple recipient management
- **Message Actions**: Flag, tag, move to junk, delete without reading
- **Print & Share**: Print emails to PDF and share functionality
- **Email Signatures**: Support for email signatures
- **File Sharing**: Share files through the platform

## Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/terra_crypt_email.git
cd terra_crypt_email
```

2. Install dependencies:
```bash
flutter pub get
```

3. Create a `.env` file in the root directory with your email server settings:
```env
# Email Server Configuration
IMAP_SERVER=imap.gmail.com
IMAP_PORT=993
SMTP_SERVER=smtp.gmail.com
SMTP_PORT=587
```

4. Run the app:
```bash
flutter run
```

## Configuration

### Email Server Settings

The app supports various email providers. Here are common configurations:

#### Gmail
- IMAP Server: `imap.gmail.com`
- IMAP Port: `993`
- SMTP Server: `smtp.gmail.com`
- SMTP Port: `587`

#### Outlook/Hotmail
- IMAP Server: `outlook.office365.com`
- IMAP Port: `993`
- SMTP Server: `smtp-mail.outlook.com`
- SMTP Port: `587`

#### Yahoo
- IMAP Server: `imap.mail.yahoo.com`
- IMAP Port: `993`
- SMTP Server: `smtp.mail.yahoo.com`
- SMTP Port: `587`

## Usage

### Login
1. Enter your email address and password
2. Configure server settings (IMAP/SMTP servers and ports)
3. Tap "Login" to connect to your email server

### Composing Emails
1. Tap the compose button (pencil icon)
2. Enter recipients in the "To" field
3. Add CC/BCC recipients if needed
4. Enter subject and compose your message
5. Attach files using the attachment button
6. Tap send to send the email

### Managing Messages
- **Swipe right to left**: Delete message
- **Swipe left to right**: Mark as read/unread
- **Long press**: Access additional options (reply, forward, flag, delete)
- **Search**: Use the search icon to find specific messages

### Contacts
- Add contacts with name, email, phone, company, and notes
- Search contacts by name, email, or company
- Select contacts when composing emails

## Architecture

The app follows a clean architecture pattern with:

- **Models**: Email message and contact data structures
- **Providers**: State management using Provider pattern
- **Services**: Email and contacts business logic
- **Screens**: UI components and navigation
- **Utils**: Theme and utility functions

## Dependencies

- `enough_mail`: IMAP/SMTP protocol support
- `flutter_quill`: Rich text editing
- `html_editor_enhanced`: HTML email composition
- `flutter_slidable`: Swipe gestures
- `sqflite`: Local database storage
- `provider`: State management
- `share_plus`: File sharing
- `printing`: PDF generation
- `file_picker`: File selection

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue on GitHub. 