import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';

extension ClinicStrings on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
}

String ticketStatus(AppLocalizations s, TicketStatus status) =>
    switch (status) {
      TicketStatus.waiting => s.waiting,
      TicketStatus.called => s.called,
      TicketStatus.deferred => s.deferred,
      TicketStatus.completed => s.completed,
    };

String writeProblem(AppLocalizations s, ClinicIssue issue) => switch (issue) {
  ClinicIssue.access => s.accessError,
  ClinicIssue.stale => s.staleError,
  ClinicIssue.unavailable => s.offlineWrite,
  ClinicIssue.credentials || ClinicIssue.storage => s.saveError,
};

class ClinicPage extends StatelessWidget {
  const ClinicPage({
    required this.title,
    required this.children,
    this.actions,
    this.maxWidth = 920,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class QueueBadge extends StatelessWidget {
  const QueueBadge(this.status, {super.key});
  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, foreground, icon) = switch (status) {
      TicketStatus.waiting => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.schedule,
      ),
      TicketStatus.called => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.notifications_active_outlined,
      ),
      TicketStatus.deferred => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.pause_circle_outline,
      ),
      TicketStatus.completed => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
        Icons.check_circle_outline,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foreground, size: 17),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                ticketStatus(context.strings, status),
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
