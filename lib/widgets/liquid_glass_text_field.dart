import 'package:flutter/material.dart';
import 'dart:ui';
import '../utils/theme.dart';

class LiquidGlassTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool is_password;
  final String? Function(String?)? validator;
  final VoidCallback? on_field_submitted;
  final TextInputType? keyboard_type;
  final bool enabled;
  final Widget? prefix_icon;
  final Widget? suffix_icon;
  final int? max_lines;
  final int? min_lines;
  final bool expands;
  final TextCapitalization text_capitalization;
  final bool autofocus;
  final FocusNode? focus_node;
  final VoidCallback? on_tap;
  final ValueChanged<String>? on_changed;

  const LiquidGlassTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.is_password = false,
    this.validator,
    this.on_field_submitted,
    this.keyboard_type,
    this.enabled = true,
    this.prefix_icon,
    this.suffix_icon,
    this.max_lines = 1,
    this.min_lines,
    this.expands = false,
    this.text_capitalization = TextCapitalization.none,
    this.autofocus = false,
    this.focus_node,
    this.on_tap,
    this.on_changed,
  });

  @override
  State<LiquidGlassTextField> createState() => _LiquidGlassTextFieldState();
}

class _LiquidGlassTextFieldState extends State<LiquidGlassTextField> {
  bool _obscure_password = true;
  bool _is_focused = false;

  @override
  Widget build(BuildContext context) {
    final screen_width = MediaQuery.of(context).size.width;
    final is_mobile = screen_width <= 768;
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: TextStyle(
              fontSize: is_mobile ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  offset: const Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          SizedBox(height: is_mobile ? 6 : 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: widget.expands ? null : (is_mobile ? 48 : (is_tablet ? 50 : 52)),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: _is_focused ? 0.15 : 0.1),
                border: Border.all(
                  color: _is_focused 
                      ? AppTheme.gold_primary.withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.25),
                  width: _is_focused ? 2.0 : 1.5,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Focus(
                onFocusChange: (has_focus) {
                  setState(() {
                    _is_focused = has_focus;
                  });
                },
                child: TextFormField(
                  controller: widget.controller,
                  obscureText: widget.is_password && _obscure_password,
                  validator: widget.validator,
                  onFieldSubmitted: widget.on_field_submitted != null ? (_) => widget.on_field_submitted!() : null,
                  keyboardType: widget.keyboard_type,
                  enabled: widget.enabled,
                  maxLines: widget.expands ? null : (widget.max_lines ?? 1),
                  minLines: widget.expands ? null : widget.min_lines,
                  expands: widget.expands,
                  textCapitalization: widget.text_capitalization,
                  autofocus: widget.autofocus,
                  focusNode: widget.focus_node,
                  onTap: widget.on_tap,
                  onChanged: widget.on_changed,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: is_mobile ? 14 : 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: is_mobile ? 14 : 16,
                      vertical: is_mobile ? 12 : 14,
                    ),
                    prefixIcon: widget.prefix_icon != null ? Padding(
                      padding: EdgeInsets.only(
                        left: is_mobile ? 8 : 10,
                        right: is_mobile ? 4 : 6,
                      ),
                      child: IconTheme(
                        data: IconThemeData(
                          color: Colors.white.withValues(alpha: 0.7),
                          size: is_mobile ? 20 : 22,
                        ),
                        child: widget.prefix_icon!,
                      ),
                    ) : null,
                    suffixIcon: _build_suffix_icon(is_mobile),
                  ),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: is_mobile ? 14 : 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget? _build_suffix_icon(bool is_mobile) {
    if (widget.suffix_icon != null) {
      return Padding(
        padding: EdgeInsets.only(
          left: is_mobile ? 4 : 6,
          right: is_mobile ? 8 : 10,
        ),
        child: IconTheme(
          data: IconThemeData(
            color: Colors.white.withValues(alpha: 0.7),
            size: is_mobile ? 20 : 22,
          ),
          child: widget.suffix_icon!,
        ),
      );
    }
    
    if (widget.is_password) {
      return IconButton(
        onPressed: () {
          setState(() {
            _obscure_password = !_obscure_password;
          });
        },
        icon: Icon(
          _obscure_password ? Icons.visibility : Icons.visibility_off,
          color: Colors.white.withValues(alpha: 0.7),
          size: is_mobile ? 20 : 22,
        ),
      );
    }
    
    return null;
  }
}
