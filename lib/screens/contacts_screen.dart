import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/contacts_provider.dart';
import '../models/contact.dart';
import '../utils/theme.dart';
import '../widgets/logo_widget.dart';

class ContactsScreen extends StatefulWidget {
  final bool select_mode;

  const ContactsScreen({
    super.key,
    this.select_mode = false,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _search_controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
      contacts_provider.load_contacts();
    });
  }

  @override
  void dispose() {
    _search_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoWidget(size: 24, show_text: false),
            const SizedBox(width: 12),
            const Text('Contacts'),
          ],
        ),
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ContactSearchDelegate(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _search_controller,
              decoration: const InputDecoration(
                labelText: 'Search contacts',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
                contacts_provider.set_search_query(value);
              },
            ),
          ),
          Expanded(
            child: Consumer<ContactsProvider>(
              builder: (context, contacts_provider, child) {
                if (contacts_provider.is_loading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.gold_primary,
                    ),
                  );
                }

                if (contacts_provider.contacts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No contacts found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: contacts_provider.contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts_provider.contacts[index];
                    return _build_contact_tile(contact, contacts_provider);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.select_mode
          ? null
          : FloatingActionButton(
              onPressed: () {
                _show_contact_dialog(context);
              },
              backgroundColor: AppTheme.gold_primary,
              foregroundColor: Colors.black,
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _build_contact_tile(Contact contact, ContactsProvider contacts_provider) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.gold_primary,
        child: Text(
          contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        contact.name,
        style: TextStyle(
          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contact.email,
            style: TextStyle(
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
          ),
          if (contact.company != null) Text(
            contact.company!,
            style: TextStyle(
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
          ),
        ],
      ),
      trailing: widget.select_mode
          ? IconButton(
              icon: Icon(
                Icons.check,
                color: AppTheme.gold_primary,
              ),
              onPressed: () {
                Navigator.pop(context, contact);
              },
            )
          : PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _show_contact_dialog(context, contact: contact);
                    break;
                  case 'delete':
                    _show_delete_confirmation(context, contact, contacts_provider);
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: AppTheme.error_color, size: 20),
                      const SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: AppTheme.error_color)),
                    ],
                  ),
                ),
              ],
            ),
      onTap: widget.select_mode
          ? () {
              Navigator.pop(context, contact);
            }
          : null,
    );
  }

  void _show_contact_dialog(BuildContext context, {Contact? contact}) {
    final name_controller = TextEditingController(text: contact?.name ?? '');
    final email_controller = TextEditingController(text: contact?.email ?? '');
    final phone_controller = TextEditingController(text: contact?.phone ?? '');
    final company_controller = TextEditingController(text: contact?.company ?? '');
    final notes_controller = TextEditingController(text: contact?.notes ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(contact == null ? 'Add Contact' : 'Edit Contact'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name_controller,
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: email_controller,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phone_controller,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: company_controller,
                decoration: const InputDecoration(
                  labelText: 'Company',
                  prefixIcon: Icon(Icons.business),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notes_controller,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (name_controller.text.isEmpty || email_controller.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name and email are required')),
                );
                return;
              }

              final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
              final new_contact = Contact(
                id: contact?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: name_controller.text,
                email: email_controller.text,
                phone: phone_controller.text.isNotEmpty ? phone_controller.text : null,
                company: company_controller.text.isNotEmpty ? company_controller.text : null,
                notes: notes_controller.text.isNotEmpty ? notes_controller.text : null,
                created_at: contact?.created_at ?? DateTime.now(),
                updated_at: DateTime.now(),
              );

              if (contact == null) {
                contacts_provider.add_contact(new_contact);
              } else {
                contacts_provider.update_contact(new_contact);
              }

              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold_primary,
              foregroundColor: Colors.black,
            ),
            child: Text(contact == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _show_delete_confirmation(BuildContext context, Contact contact, ContactsProvider contacts_provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              contacts_provider.delete_contact(contact.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error_color,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class ContactSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
    contacts_provider.set_search_query(query);
    
    return Consumer<ContactsProvider>(
      builder: (context, contacts_provider, child) {
        final contacts = contacts_provider.contacts;
        
        if (contacts.isEmpty) {
          return const Center(child: Text('No contacts found'));
        }

        return ListView.builder(
          itemCount: contacts.length,
          itemBuilder: (context, index) {
            final contact = contacts[index];
            return ListTile(
              title: Text(contact.name),
              subtitle: Text(contact.email),
              onTap: () {
                close(context, contact.email);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('Search for contacts...'));
  }
} 