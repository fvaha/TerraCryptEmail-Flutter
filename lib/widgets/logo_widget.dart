import 'package:flutter/material.dart';
import '../utils/theme.dart';

class LogoWidget extends StatelessWidget {
  final double? size;
  final bool show_text;
  final Color? color;

  const LogoWidget({
    super.key,
    this.size,
    this.show_text = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    final text_color = is_dark ? Colors.white : Colors.black;
    
    final logo_size = size ?? 64.0; // Increased default size from 48 to 64
    final text_size = logo_size * 0.4;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo icon using the appropriate logo based on theme
        Container(
          width: logo_size,
          height: logo_size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            // Removed shadow for cleaner look
          ),
          child: ClipOval(
            child: Image.asset(
              // Use black logo for light mode, existing logo for dark mode
              is_dark 
                  ? 'assets/images/clean-logo-mail.png'
                  : 'assets/images/mail-clean-black-logo.png',
              width: logo_size,
              height: logo_size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to a styled icon if image fails to load
                return Container(
                  width: logo_size,
                  height: logo_size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.gold_primary,
                  ),
                  child: Icon(
                    Icons.email,
                    color: Colors.white,
                    size: logo_size * 0.6,
                  ),
                );
              },
            ),
          ),
        ),
        if (show_text) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'TerraCrypt',
                style: TextStyle(
                  fontSize: text_size,
                  fontWeight: FontWeight.bold,
                  color: text_color,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Email',
                style: TextStyle(
                  fontSize: text_size * 0.7,
                  fontWeight: FontWeight.w500,
                  color: Colors.amber[600],
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
} 