import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models.dart';
import '../store.dart';

// ===========================================================================
// Member 5: Emergency information card and contacts
// ===========================================================================
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _addContact(BuildContext context) async {
    final c = await showDialog<Contact>(
      context: context,
      builder: (_) => const _AddContactDialog(),
    );
    if (c != null) store.addContact(c);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tt = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        final p = store.profile;
        String orDash(String v) => v.isEmpty ? 'Not set' : v;

        return Scaffold(
          appBar: AppBar(title: const Text('Emergency info')),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                color: cs.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.emergency, color: cs.onErrorContainer),
                        const SizedBox(width: 8),
                        Text('Medical ID',
                            style: tt.titleLarge
                                ?.copyWith(color: cs.onErrorContainer)),
                      ]),
                      const SizedBox(height: 12),
                      DefaultTextStyle.merge(
                        style: TextStyle(color: cs.onErrorContainer),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Name: ${orDash(p.name)}'),
                            Text('Blood type: ${orDash(p.bloodType)}'),
                            Text('Allergies: ${orDash(p.allergies)}'),
                            if (store.medications.isNotEmpty)
                              Text(
                                  'Medicines: ${store.medications.map((m) => m.name).join(', ')}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Edit name, blood type and allergies in the Profile tab.',
                        style: TextStyle(
                            fontSize: 12, color: cs.onErrorContainer),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
                child: Text('Emergency contacts', style: tt.titleMedium),
              ),
              if (store.contacts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('No contacts yet. Add someone who should be called in an emergency.'),
                ),
              for (final c in store.contacts)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(c.name),
                    subtitle: Text(
                        '${c.phone}${c.relation.isEmpty ? '' : ' · ${c.relation}'}\nTap to copy the number'),
                    isThreeLine: true,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: c.phone));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Number copied')));
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => store.deleteContact(c.id),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.person_add),
            label: const Text('Add contact'),
            onPressed: () => _addContact(context),
          ),
        );
      },
    );
  }
}

class _AddContactDialog extends StatefulWidget {
  const _AddContactDialog();

  @override
  State<_AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<_AddContactDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _relation = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _relation.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      setState(() => _error = 'Name and phone number are required.');
      return;
    }
    Navigator.pop(
      context,
      Contact(
        id: newId(),
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        relation: _relation.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add emergency contact'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
            TextField(
              controller: _relation,
              decoration: const InputDecoration(
                  labelText: 'Relation (optional)', hintText: 'e.g. Mother'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
