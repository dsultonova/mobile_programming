     import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<String> _nationalityCodes = [
    'AU',
    'BR',
    'CA',
    'CH',
    'DE',
    'DK',
    'ES',
    'FI',
    'FR',
    'GB',
    'IE',
    'IN',
    'IR',
    'MX',
    'NL',
    'NO',
    'NZ',
    'TR',
    'US',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: BlocBuilder<SettingsCubit, dynamic>(
        builder: (context, state) {
          final settings = context.read<SettingsCubit>().state;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text('Use a dark app theme'),
                value: settings.darkMode,
                onChanged: (value) {
                  context.read<SettingsCubit>().setDarkMode(value);
                },
              ),
              const Divider(),
              const ListTile(
                title: Text('People per page'),
                subtitle: Text('Choose how many people to load'),
              ),
              RadioGroup<int>(
                groupValue: settings.pageSize,
                onChanged: (value) {
                  if (value != null) {
                    context.read<SettingsCubit>().setPageSize(value);
                  }
                },
                child: const Column(
                  children: [
                    RadioListTile<int>(
                      title: Text('10 people'),
                      value: 10,
                    ),
                    RadioListTile<int>(
                      title: Text('20 people'),
                      value: 20,
                    ),
                    RadioListTile<int>(
                      title: Text('50 people'),
                      value: 50,
                    ),
                  ],
                ),
              ),
              const Divider(),
              const ListTile(
                title: Text('Nationalities'),
                subtitle: Text(
                  'Choose nationalities or leave all unselected for all people',
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _nationalityCodes.map((code) {
                  return FilterChip(
                    label: Text(code),
                    selected: settings.nationalities.contains(code),
                    onSelected: (_) {
                      context
                          .read<SettingsCubit>()
                          .toggleNationality(code);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<SettingsCubit>().reset();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings reset to defaults'),
                    ),
                  );
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
              ),
            ],
          );
        },
      ),
    );
  }
}