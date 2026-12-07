import 'package:flutter/material.dart';

import '../../../core/theme.dart';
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

/// The color pair and icon that represent a ticket status everywhere.
(StatusTone, IconData) statusStyle(BuildContext context, TicketStatus status) {
  final palette = ClinicPalette.of(context);
  return switch (status) {
    TicketStatus.waiting => (palette.waiting, Icons.schedule_rounded),
    TicketStatus.called => (palette.called, Icons.notifications_active_rounded),
    TicketStatus.deferred => (palette.deferred, Icons.pause_circle_rounded),
    TicketStatus.completed => (palette.completed, Icons.check_circle_rounded),
  };
}

/// Scaffold with a branded app bar and a centered, width-limited list body.
class ClinicPage extends StatelessWidget {
  const ClinicPage({
    required this.title,
    required this.children,
    this.actions,
    this.maxWidth = 920,
    this.showLogo = false,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final double maxWidth;
  final bool showLogo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: showLogo ? 16 : null,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLogo) ...[
            const ClinicLogo(size: 36),
            const SizedBox(width: 12),
          ],
          Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: actions,
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// The rounded gradient logo mark.
class ClinicLogo extends StatelessWidget {
  const ClinicLogo({this.size = 44, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: ClinicBrand.gradient,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        Icons.medical_services_rounded,
        color: Colors.white,
        size: size * 0.55,
      ),
    ),
  );
}

/// A gradient banner used for page headers.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.footer,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = ClinicPalette.of(context);
    final theme = Theme.of(context);
    final onHero = palette.onHero;
    return Container(
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -36,
            top: -36,
            child: _Halo(size: 150, color: onHero.withValues(alpha: 0.10)),
          ),
          PositionedDirectional(
            end: 40,
            bottom: -54,
            child: _Halo(size: 110, color: onHero.withValues(alpha: 0.07)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: onHero.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: onHero, size: 26),
                    ),
                    const Spacer(),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(color: onHero),
                ),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onHero.withValues(alpha: 0.88),
                      height: 1.4,
                    ),
                  ),
                ],
                if (footer case final footer?) ...[
                  const SizedBox(height: 14),
                  footer,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

/// A translucent pill that sits on top of a [HeroBanner].
class HeroChip extends StatelessWidget {
  const HeroChip({required this.icon, required this.label, super.key});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final onHero = ClinicPalette.of(context).onHero;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: onHero.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: onHero),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: onHero),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded status pill with an icon and the localized status name.
class QueueBadge extends StatelessWidget {
  const QueueBadge(this.status, {this.large = false, super.key});
  final TicketStatus status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = statusStyle(context, status);
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.container,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 14 : 10,
          vertical: large ? 8 : 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: tone.accent, size: large ? 20 : 16),
            SizedBox(width: large ? 8 : 6),
            Flexible(
              child: Text(
                ticketStatus(context.strings, status),
                style: (large ? text.titleSmall : text.labelMedium)?.copyWith(
                  color: tone.onContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum NoticeKind { info, warning, error }

/// An inline, screen-reader-announced message with an icon.
class Notice extends StatelessWidget {
  const Notice(
    this.message, {
    this.kind = NoticeKind.error,
    this.action,
    super.key,
  });
  final String message;
  final NoticeKind kind;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = ClinicPalette.of(context);
    final (tone, icon) = switch (kind) {
      NoticeKind.info => (palette.waiting, Icons.info_rounded),
      NoticeKind.warning => (palette.deferred, Icons.cloud_off_rounded),
      NoticeKind.error => (palette.danger, Icons.error_rounded),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: tone.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      color: tone.onContainer,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            if (action case final action?)
              Align(alignment: AlignmentDirectional.centerEnd, child: action),
          ],
        ),
      ),
    );
  }
}

/// A small uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {this.trailing, super.key});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: theme.textTheme.titleMedium),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A rounded square showing a ticket number.
class TicketNumber extends StatelessWidget {
  const TicketNumber(this.number, {required this.status, super.key});
  final int number;
  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, _) = statusStyle(context, status);
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          '$number',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: tone.onContainer, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
