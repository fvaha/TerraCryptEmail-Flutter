import 'package:flutter/material.dart';
// import 'package:flutter_widget_from_html/flutter_widget_from_html.dart'; // Temporarily disabled

class EmailEditor extends StatefulWidget {
  final String initialValue;
  final Function(String) onChanged;
  final String hint;
  final bool isReadOnly;

  const EmailEditor({
    super.key,
    this.initialValue = '',
    required this.onChanged,
    this.hint = 'Compose your message...',
    this.isReadOnly = false,
  });

  @override
  State<EmailEditor> createState() => _EmailEditorState();
}

class _EmailEditorState extends State<EmailEditor> {
  late TextEditingController _controller;
  String _current_html = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _current_html = widget.initialValue;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update_html(String html) {
    setState(() {
      _current_html = html;
    });
    widget.onChanged(html);
  }

  Widget _build_toolbar() {
    if (widget.isReadOnly) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _build_toolbar_button(
              icon: Icons.format_bold,
              onPressed: () => _insert_tag('<strong>', '</strong>'),
              tooltip: 'Bold',
            ),
            _build_toolbar_button(
              icon: Icons.format_italic,
              onPressed: () => _insert_tag('<em>', '</em>'),
              tooltip: 'Italic',
            ),
            _build_toolbar_button(
              icon: Icons.format_underline,
              onPressed: () => _insert_tag('<u>', '</u>'),
              tooltip: 'Underline',
            ),
            const VerticalDivider(width: 1),
            _build_toolbar_button(
              icon: Icons.format_list_bulleted,
              onPressed: () => _insert_list('ul'),
              tooltip: 'Bullet List',
            ),
            _build_toolbar_button(
              icon: Icons.format_list_numbered,
              onPressed: () => _insert_list('ol'),
              tooltip: 'Numbered List',
            ),
            const VerticalDivider(width: 1),
            _build_toolbar_button(
              icon: Icons.link,
              onPressed: _insert_link,
              tooltip: 'Insert Link',
            ),
            _build_toolbar_button(
              icon: Icons.image,
              onPressed: _insert_image,
              tooltip: 'Insert Image',
            ),
            const SizedBox(width: 16),
            _build_toolbar_button(
              icon: Icons.code,
              onPressed: _toggle_html_view,
              tooltip: 'Toggle HTML',
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_toolbar_button({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: Icon(icon, size: 20),
        onPressed: onPressed,
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.grey[700],
        ),
      ),
    );
  }

  void _insert_tag(String open_tag, String close_tag) {
    final selection = _controller.selection;
    if (selection.isCollapsed) {
      // No selection, insert tags around cursor
      final text = _controller.text;
      final new_text = text.substring(0, selection.baseOffset) +
          open_tag + close_tag +
          text.substring(selection.baseOffset);
      _controller.text = new_text;
      _controller.selection = TextSelection.collapsed(
        offset: selection.baseOffset + open_tag.length,
      );
    } else {
      // Wrap selection with tags
      final selected_text = _controller.text.substring(
        selection.start,
        selection.end,
      );
      final new_text = _controller.text.substring(0, selection.start) +
          open_tag + selected_text + close_tag +
          _controller.text.substring(selection.end);
      _controller.text = new_text;
      _controller.selection = TextSelection.collapsed(
        offset: selection.end + open_tag.length + close_tag.length,
      );
    }
    _update_html(_controller.text);
  }

  void _insert_list(String list_type) {
    final selection = _controller.selection;
    final list_item = '<li>List item</li>';
    final list_html = '<$list_type>$list_item</$list_type>';
    
    final text = _controller.text;
    final new_text = text.substring(0, selection.baseOffset) +
        list_html +
        text.substring(selection.baseOffset);
    _controller.text = new_text;
    _controller.selection = TextSelection.collapsed(
      offset: selection.baseOffset + list_html.length,
    );
    _update_html(_controller.text);
  }

  void _insert_link() {
    _show_dialog(
      title: 'Insert Link',
      hint: 'Enter URL',
      onConfirm: (url) {
        if (url.isNotEmpty) {
          _insert_tag('<a href="$url">', '</a>');
        }
      },
    );
  }

  void _insert_image() {
    _show_dialog(
      title: 'Insert Image',
      hint: 'Enter image URL',
      onConfirm: (url) {
        if (url.isNotEmpty) {
          final img_tag = '<img src="$url" alt="Image" style="max-width: 100%; height: auto;" />';
          final text = _controller.text;
          final selection = _controller.selection;
          final new_text = text.substring(0, selection.baseOffset) +
              img_tag +
              text.substring(selection.baseOffset);
          _controller.text = new_text;
          _controller.selection = TextSelection.collapsed(
            offset: selection.baseOffset + img_tag.length,
          );
          _update_html(_controller.text);
        }
      },
    );
  }

  void _toggle_html_view() {
    // This could be expanded to show HTML source
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('HTML view toggle - coming soon')),
    );
  }

  void _show_dialog({
    required String title,
    required String hint,
    required Function(String) onConfirm,
  }) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm(controller.text);
            },
            child: const Text('Insert'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _build_toolbar(),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: widget.isReadOnly
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _current_html,
                      style: const TextStyle(fontSize: 16),
                    ),
                  )
                : TextField(
                    controller: _controller,
                    maxLines: null,
                    expands: true,
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    onChanged: _update_html,
                  ),
          ),
        ),
      ],
    );
  }
} 