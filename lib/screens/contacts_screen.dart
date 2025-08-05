import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/contacts_provider.dart';
import '../models/contact.dart';
import '../utils/theme.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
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
                  return const Center(child: CircularProgressIndicator());
                }

                if (contacts_provider.contacts.isEmpty) {
                  return const Center(
                    child: Text('No contacts found'),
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
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _build_contact_tile(Contact contact, ContactsProvider contacts_provider) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.primary_color,
        child: Text(
          contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(contact.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(contact.email),
          if (contact.company != null) Text(contact.company!),
        ],
      ),
      trailing: widget.select_mode
          ? IconButton(
              icon: const Icon(Icons.check),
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
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error_color),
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