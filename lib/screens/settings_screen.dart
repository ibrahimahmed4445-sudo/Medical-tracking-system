import 'package:flutter/material.dart';
import '../store.dart';

// ===========================================================================
// Member 5: Appearance and accessibility settings
// ===========================================================================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<MapEntry<String, int>> _colors = [
    MapEntry('Teal', 0xFF00897B),
    MapEntry('Blue', 0xFF1E88E5),
    MapEntry('Purple', 0xFF8E24AA),
    MapEntry('Orange', 0xFFF4511E),
    MapEntry('Pink', 0xFFD81B60),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tt = Theme.of(context).textTheme;
        final p = store.profile;
        return Scaffold(
          appBar: AppBar(title: const Text('Appearance & accessibility')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: p.darkMode,
                onChanged: store.setDarkMode,
              ),
              const Divider(height: 32),
              Text('Text size', style: tt.titleMedium),
              const SizedBox(height: 4),
              const Text('Make the whole app easier to read.'),
              const SizedBox(height: 12),
              SegmentedButton<double>(
                segments: const [
                  ButtonSegment(value: 0.9, label: Text('Small')),
                  ButtonSegment(value: 1.0, label: Text('Normal')),
                  ButtonSegment(value: 1.2, label: Text('Large')),
                  ButtonSegment(value: 1.4, label: Text('XL')),
                ],
                selected: {p.textScale},
                onSelectionChanged: (s) => store.setTextScale(s.first),
              ),
              const SizedBox(height: 8),
              Card(
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Preview: Take Paracetamol 500 mg at 8:00 AM.'),
                ),
              ),
              const Divider(height: 32),
              Text('Theme color', style: tt.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final c in _colors)
                    Column(
                      children: [
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => store.setSeedColor(c.value),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: Color(c.value),
                            child: p.seedColor == c.value
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(c.key, style: tt.bodySmall),
                      ],
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
