import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../domain/clinic.dart';
import '../domain/clinic_repository.dart';
import 'clinic_widgets.dart';
import 'queue_cubit.dart';
import 'session_cubit.dart';

class ClinicHome extends StatelessWidget {
  const ClinicHome({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionCubit, SessionState>(
    builder: (context, state) {
      final s = context.strings;
      final repository = context.read<SessionCubit>().repository;
      final session = state.session;
      return ClinicPage(
        key: ValueKey((session?.userId, session?.role)),
        title: s.appTitle,
        showLogo: session == null,
        actions: [
          if (session != null)
            TextButton.icon(
              onPressed: state.working
                  ? null
                  : context.read<SessionCubit>().signOut,
              icon: Icon(
                repository.isDemo
                    ? Icons.swap_horiz_rounded
                    : Icons.logout_rounded,
                size: 20,
              ),
              label: Text(repository.isDemo ? s.leave : s.signOut),
            ),
          IconButton(
            tooltip: s.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
        children: [
          if (state.loading)
            const _Loading()
          else if (state.streamFailed)
            Notice(
              state.issue == ClinicIssue.access ? s.accessError : s.loadError,
              action: TextButton.icon(
                onPressed: context.read<SessionCubit>().connect,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(s.retry),
              ),
            )
          else if (session == null)
            _Welcome(isDemo: repository.isDemo, state: state)
          else ...[
            if (state.signOutFailed) ...[
              Notice(s.signOutError),
              const SizedBox(height: 12),
            ],
            BlocProvider(
              create: (_) => QueueCubit(repository, session),
              child: _QueuePanel(
                session: session,
                isDemo: repository.isDemo,
                sessionBusy: state.working,
              ),
            ),
          ],
        ],
      );
    },
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 48),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _Welcome extends StatefulWidget {
  const _Welcome({required this.isDemo, required this.state});
  final bool isDemo;
  final SessionState state;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<SessionCubit>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final busy = widget.state.working;
    final cubit = context.read<SessionCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroBanner(
          icon: Icons.confirmation_number_rounded,
          title: s.welcome,
          subtitle: s.welcomeInfo,
          footer: widget.isDemo
              ? HeroChip(icon: Icons.science_rounded, label: s.demo)
              : null,
        ),
        const SizedBox(height: 24),
        if (widget.isDemo) ...[
          SectionLabel(s.chooseView),
          _RoleTile(
            icon: Icons.person_rounded,
            title: s.patient,
            subtitle: s.patientInfo,
            accent: ClinicPalette.of(context).waiting,
            onTap: busy ? null : () => cubit.demo(ClinicRole.patient),
          ),
          const SizedBox(height: 12),
          _RoleTile(
            icon: Icons.badge_rounded,
            title: s.staff,
            subtitle: s.staffInfo,
            accent: ClinicPalette.of(context).called,
            onTap: busy ? null : () => cubit.demo(ClinicRole.staff),
          ),
        ] else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _email,
                      enabled: !busy,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: s.email,
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        return email.length <= 254 &&
                                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                    .hasMatch(email)
                            ? null
                            : s.credentialsError;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      enabled: !busy,
                      obscureText: _hidePassword,
                      autocorrect: false,
                      enableSuggestions: false,
                      onFieldSubmitted: (_) {
                        if (!busy) _signIn();
                      },
                      decoration: InputDecoration(
                        labelText: s.password,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _hidePassword
                              ? s.showPassword
                              : s.hidePassword,
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          value != null &&
                              value.isNotEmpty &&
                              value.length <= 1024
                          ? null
                          : s.credentialsError,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: busy ? null : _signIn,
                      child: Text(s.signIn),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (busy) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ],
        if (widget.state.issue != null) ...[
          const SizedBox(height: 16),
          Notice(
            widget.state.issue == ClinicIssue.access
                ? s.accessError
                : s.signInError,
          ),
        ],
      ],
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final StatusTone accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.container,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent.accent, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueuePanel extends StatelessWidget {
  const _QueuePanel({
    required this.session,
    required this.isDemo,
    required this.sessionBusy,
  });
  final ClinicSession session;
  final bool isDemo;
  final bool sessionBusy;

  @override
  Widget build(BuildContext context) => BlocBuilder<QueueCubit, QueueState>(
    builder: (context, state) {
      final s = context.strings;
      final snapshot = state.snapshot;
      final staff = session.role == ClinicRole.staff;
      final hero = HeroBanner(
        icon: staff ? Icons.badge_rounded : Icons.person_rounded,
        title: staff ? s.staff : s.patient,
        subtitle: staff ? s.staffInfo : s.welcomeInfo,
        footer: snapshot == null
            ? null
            : Semantics(
                liveRegion: true,
                child: HeroChip(
                  icon: isDemo
                      ? Icons.science_rounded
                      : snapshot.cached
                      ? Icons.cloud_off_rounded
                      : Icons.sync_rounded,
                  label: isDemo
                      ? s.localDemo
                      : snapshot.cached
                      ? s.cached
                      : s.live,
                ),
              ),
      );
      if (state.loading) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [hero, const _Loading()],
        );
      }
      if (snapshot == null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hero,
            const SizedBox(height: 20),
            Notice(
              state.readIssue == ClinicIssue.access
                  ? s.accessError
                  : s.loadError,
              action: TextButton.icon(
                onPressed: context.read<QueueCubit>().reload,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(s.retry),
              ),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hero,
          const SizedBox(height: 20),
          if (staff) ...[
            _QueueStats(tickets: snapshot.tickets),
            const SizedBox(height: 24),
            SectionLabel(
              s.activeTickets,
              trailing: _CountPill(snapshot.tickets.length),
            ),
            if (state.saving) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
            ],
            if (state.writeIssue case final issue?) ...[
              Notice(writeProblem(s, issue)),
              const SizedBox(height: 12),
            ],
            if (snapshot.tickets.isEmpty)
              _EmptyState(icon: Icons.inbox_rounded, title: s.emptyQueue),
            for (final ticket in snapshot.tickets)
              Padding(
                key: ValueKey(ticket.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: _DeskTicket(
                  ticket: ticket,
                  enabled: !sessionBusy && !state.saving && !snapshot.cached,
                ),
              ),
          ] else if (snapshot.tickets.firstOrNull case final ticket?)
            _PatientTicket(ticket: ticket, cached: snapshot.cached)
          else if (snapshot.cached)
            Notice(s.waitingForSync, kind: NoticeKind.info)
          else
            _EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: s.noTicket,
              message: s.noTicketHelp,
            ),
        ],
      );
    },
  );
}

class _QueueStats extends StatelessWidget {
  const _QueueStats({required this.tickets});
  final List<QueueTicket> tickets;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Row(
      children: [
        for (final (index, status) in const [
          TicketStatus.waiting,
          TicketStatus.called,
          TicketStatus.deferred,
        ].indexed) ...[
          if (index > 0) const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              status: status,
              label: ticketStatus(s, status),
              count: tickets.where((ticket) => ticket.status == status).length,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.status,
    required this.label,
    required this.count,
  });
  final TicketStatus status;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = statusStyle(context, status);
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: tone.accent, size: 22),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, this.message});
  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 30,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (message case final message?) ...[
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PatientTicket extends StatelessWidget {
  const _PatientTicket({required this.ticket, required this.cached});
  final QueueTicket ticket;
  final bool cached;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final (tone, icon) = statusStyle(context, ticket.status);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: tone.accent),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
            child: Column(
              children: [
                Text(
                  s.yourTicket.toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                ExcludeSemantics(
                  child: Container(
                    width: 128,
                    height: 128,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone.container,
                      border: Border.all(color: tone.accent, width: 3),
                    ),
                    child: Text(
                      '${ticket.number}',
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: tone.onContainer,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  liveRegion: true,
                  child: Column(
                    children: [
                      Text(
                        s.ticket(ticket.number),
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      QueueBadge(ticket.status, large: true),
                    ],
                  ),
                ),
                if (!cached) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tone.container,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: tone.accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            switch (ticket.status) {
                              TicketStatus.waiting => s.waitingHelp,
                              TicketStatus.called => s.calledHelp,
                              TicketStatus.deferred => s.deferredHelp,
                              TicketStatus.completed => s.completedHelp,
                            },
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: tone.onContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (ticket.updatedAt case final time?) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.update_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.updated(
                            MaterialLocalizations.of(context).formatTimeOfDay(
                              TimeOfDay.fromDateTime(time.toLocal()),
                            ),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeskTicket extends StatelessWidget {
  const _DeskTicket({required this.ticket, required this.enabled});
  final QueueTicket ticket;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final cubit = context.read<QueueCubit>();
    final actions = switch (ticket.status) {
      TicketStatus.waiting => [
        (TicketStatus.called, s.call, Icons.campaign_rounded, true),
      ],
      TicketStatus.called => [
        (TicketStatus.deferred, s.defer, Icons.pause_rounded, false),
        (TicketStatus.completed, s.complete, Icons.check_rounded, true),
      ],
      TicketStatus.deferred => [
        (TicketStatus.called, s.recall, Icons.replay_rounded, true),
      ],
      TicketStatus.completed => <(TicketStatus, String, IconData, bool)>[],
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TicketNumber(ticket.number, status: ticket.status),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.ticket(ticket.number),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      QueueBadge(ticket.status),
                    ],
                  ),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final (index, (next, label, icon, primary))
                      in actions.indexed) ...[
                    if (index > 0) const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: primary
                            ? OutlinedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                disabledBackgroundColor: theme
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.08),
                                side: BorderSide.none,
                              )
                            : null,
                        onPressed: enabled
                            ? () => cubit.advance(ticket, next)
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 19),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
