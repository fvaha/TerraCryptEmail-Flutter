import 'package:flutter/material.dart';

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
    final logo_color = color ?? (is_dark ? Colors.white : Colors.black);
    final text_color = is_dark ? Colors.white : Colors.black;
    
    final logo_size = size ?? 48.0;
    final text_size = logo_size * 0.4;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo icon (using a placeholder icon for now)
        Container(
          width: logo_size,
          height: logo_size,
          decoration: BoxDecoration(
            color: Colors.amber[600],
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.amber[600]!.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.security,
            color: Colors.white,
            size: logo_size * 0.6,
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