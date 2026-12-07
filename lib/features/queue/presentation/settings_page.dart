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
    final theme = Theme.of(context);
    final controller = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return ClinicPage(
      title: s.settings,
      maxWidth: 580,
      children: [
        _SettingsSection(
          icon: Icons.palette_rounded,
          title: s.theme,
          subtitle: s.appearanceInfo,
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  label: Text(s.system),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  label: Text(s.light),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  label: Text(s.dark),
                ),
              ],
              selected: {preferences.theme},
              onSelectionChanged: _saving
                  ? null
                  : (selection) =>
                        _apply(() => controller.setTheme(selection.first)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SettingsSection(
          icon: Icons.translate_rounded,
          title: s.language,
          subtitle: s.languageInfo,
          child: Column(
            children: [
              for (final (language, label) in [
                ('en', s.english),
                ('tr', s.turkish),
              ])
                _LanguageOption(
                  code: language.toUpperCase(),
                  label: label,
                  selected: preferences.language == language,
                  onTap: _saving
                      ? null
                      : () => _apply(() => controller.setLanguage(language)),
                ),
            ],
          ),
        ),
        if (_saving) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ],
        if (_failed) ...[
          const SizedBox(height: 16),
          Notice(s.preferencesError),
        ],
        const SizedBox(height: 32),
        Column(
          children: [
            const ClinicLogo(size: 40),
            const SizedBox(height: 10),
            Text(
              s.appTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String code;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        code,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: selected
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_circle_rounded, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
