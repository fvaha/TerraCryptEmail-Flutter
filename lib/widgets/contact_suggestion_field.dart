import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../providers/contacts_provider.dart';
import '../utils/theme.dart';

class ContactSuggestionField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool is_dark;
  final VoidCallback? on_contact_pick;
  final Function(String)? on_contact_selected;

  const ContactSuggestionField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.is_dark,
    this.on_contact_pick,
    this.on_contact_selected,
  });

  @override
  State<ContactSuggestionField> createState() => _ContactSuggestionFieldState();
}

class _ContactSuggestionFieldState extends State<ContactSuggestionField> {
  List<Contact> _suggestions = [];
  bool _showing_suggestions = false;
  OverlayEntry? _overlay_entry;
  final LayerLink _layer_link = LayerLink();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_on_text_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_on_text_changed);
    _remove_overlay();
    super.dispose();
  }

  void _on_text_changed() {
    final query = widget.controller.text;
    if (query.isEmpty) {
      _hide_suggestions();
      return;
    }

    final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
    final suggestions = contacts_provider.search_contacts_as_you_type(query);
    
    setState(() {
      _suggestions = suggestions;
    });

    if (suggestions.isNotEmpty) {
      _show_suggestions();
    } else {
      _hide_suggestions();
    }
  }

  void _show_suggestions() {
    if (_overlay_entry != null) return;
    
    _overlay_entry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width * 0.9,
        child: CompositedTransformFollower(
          link: _layer_link,
          showWhenUnlinked: false,
          offset: const Offset(0, 50),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              decoration: BoxDecoration(
                color: widget.is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.is_dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                shrinkWrap: true,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final contact = _suggestions[index];
                  return _build_suggestion_item(contact);
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlay_entry!);
  }

  void _hide_suggestions() {
    _remove_overlay();
  }

  void _remove_overlay() {
    _overlay_entry?.remove();
    _overlay_entry = null;
  }

  Widget _build_suggestion_item(Contact contact) {
    return InkWell(
      onTap: () {
        widget.controller.text = contact.email;
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: contact.email.length),
        );
        if (widget.on_contact_selected != null) {
          widget.on_contact_selected!(contact.email);
        }
        _hide_suggestions();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.gold_primary,
              child: Text(
                contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: widget.is_dark ? AppTheme.dark_text : AppTheme.light_text,
                    ),
                  ),
                  Text(
                    contact.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final is_mobile = MediaQuery.of(context).size.width < 600;
    
    return CompositedTransformTarget(
      link: _layer_link,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label.isNotEmpty && !is_mobile) ...[
            SizedBox(
              width: 60,
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: widget.is_dark ? AppTheme.dark_text : AppTheme.light_text,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.label.isNotEmpty && is_mobile) ...[
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: widget.is_dark ? AppTheme.dark_text : AppTheme.light_text,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Container(
            decoration: BoxDecoration(
              color: widget.is_dark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.is_dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
              ),
            ),
            child: TextField(
              controller: widget.controller,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  widget.icon,
                  color: widget.is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  size: 20,
                ),
                suffixIcon: widget.on_contact_pick != null ? IconButton(
                  onPressed: widget.on_contact_pick,
                  icon: Icon(
                    Icons.contacts,
                    color: AppTheme.gold_primary,
                    size: 20,
                  ),
                  tooltip: 'Pick from contacts',
                ) : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                hintText: widget.label.isEmpty ? 'Enter email addresses...' : null,
                hintStyle: TextStyle(
                  color: widget.is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                ),
              ),
              style: TextStyle(
                color: widget.is_dark ? AppTheme.dark_text : AppTheme.light_text,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
