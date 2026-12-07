import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/preferences.dart';
import 'clinic_widgets.dart';

class ClinicSettingsPage extends StatefulWidget {
  const ClinicSettingsPage({super.key});

  @override
  State<ClinicSettingsPage> createState() => _ClinicSettingsPageState();
}

class _ClinicSettingsPageState extends State<ClinicSettingsPage> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _apply(Future<bool> Function() change) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final success = await change();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final heading = Theme.of(context).textTheme.titleLarge;
    final controller = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return ClinicPage(
      title: s.settings,
      maxWidth: 580,
      children: [
        Text(s.theme, style: heading),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (mode, label) in [
              (ThemeMode.system, s.system),
              (ThemeMode.light, s.light),
              (ThemeMode.dark, s.dark),
            ])
              ChoiceChip(
                label: Text(label),
                selected: preferences.theme == mode,
                onSelected: _saving
                    ? null
                    : (selected) {
                        if (selected) {
                          _apply(() => controller.setTheme(mode));
                        }
                      },
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(s.language, style: heading),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (language, label) in [
              ('en', s.english),
              ('tr', s.turkish),
            ])
              ChoiceChip(
                label: Text(label),
                selected: preferences.language == language,
                onSelected: _saving
                    ? null
                    : (selected) {
                        if (selected) {
                          _apply(() => controller.setLanguage(language));
                        }
                      },
              ),
          ],
        ),
        if (_saving) const LinearProgressIndicator(),
        if (_failed)
          Semantics(liveRegion: true, child: Text(s.preferencesError)),
      ],
    );
  }
}
