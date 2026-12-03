import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _allergies;
  String _blood = '';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: store.profile.name);
    _allergies = TextEditingController(text: store.profile.allergies);
    _blood = store.profile.bloodType;
  }

  @override
  void dispose() {
    _name.dispose();
    _allergies.dispose();
    super.dispose();
  }

  void _save() {
    store.updateProfile(
      name: _name.text.trim(),
      bloodType: _blood,
      allergies: _allergies.text.trim(),
    );
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
            'This deletes all appointments, medicines and your profile from this phone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      store.clearAll();
      setState(() {
        _name.clear();
        _allergies.clear();
        _blood = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Your name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Text('Blood type', style: tt.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final b in bloodTypes)
                  ChoiceChip(
                    label: Text(b),
                    selected: _blood == b,
                    onSelected: (_) => setState(() => _blood = b),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _allergies,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Allergies',
                  hintText: 'e.g. Penicillin, peanuts',
                  prefixIcon: Icon(Icons.warning_amber),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save profile'),
            ),
            const Divider(height: 32),
            SwitchListTile(
              title: const Text('Dark mode'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: store.profile.darkMode,
              onChanged: store.setDarkMode,
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Your data'),
              subtitle: Text(
                  '${store.appointments.length} appointments · ${store.medications.length} medicines'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined),
              title: const Text('Clear all data'),
              onTap: _confirmClear,
            ),
            const AboutListTile(
              icon: Icon(Icons.info_outline),
              applicationName: 'MediTrack',
              applicationVersion: '1.0.0',
              applicationLegalese:
                  'College project. Not a substitute for professional medical advice.',
            ),
          ],
        ),
      ),
    );
  }
}
