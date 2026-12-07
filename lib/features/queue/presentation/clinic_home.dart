import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
        actions: [
          if (session != null)
            TextButton(
              onPressed: state.working
                  ? null
                  : context.read<SessionCubit>().signOut,
              child: Text(repository.isDemo ? s.leave : s.signOut),
            ),
          TextButton(
            onPressed: () => context.push('/settings'),
            child: Text(s.settings),
          ),
          const SizedBox(width: 8),
        ],
        children: [
          if (repository.isDemo) ...[
            Text(s.demo, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
          ],
          if (state.loading)
            const LinearProgressIndicator()
          else if (state.streamFailed) ...[
            Text(
              state.issue == ClinicIssue.access ? s.accessError : s.loadError,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: context.read<SessionCubit>().connect,
                child: Text(s.retry),
              ),
            ),
          ] else if (session == null)
            _Welcome(isDemo: repository.isDemo, state: state)
          else ...[
            Text(
              session.role == ClinicRole.patient ? s.patient : s.staff,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (state.signOutFailed)
              Semantics(liveRegion: true, child: Text(s.signOutError)),
            const SizedBox(height: 8),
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
    final theme = Theme.of(context);
    final busy = widget.state.working;
    final cubit = context.read<SessionCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  size: 34,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(height: 12),
                Text(
                  s.welcome,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.welcomeInfo,
                  style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(19),
            child: widget.isDemo
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.chooseView, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 13),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: busy
                                ? null
                                : () => cubit.demo(ClinicRole.patient),
                            icon: const Icon(Icons.person_outline),
                            label: Text(s.patient),
                          ),
                          OutlinedButton.icon(
                            onPressed: busy
                                ? null
                                : () => cubit.demo(ClinicRole.staff),
                            icon: const Icon(Icons.badge_outlined),
                            label: Text(s.staff),
                          ),
                        ],
                      ),
                    ],
                  )
                : Form(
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
                          decoration: InputDecoration(labelText: s.email),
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
                          obscureText: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          onFieldSubmitted: (_) {
                            if (!busy) _signIn();
                          },
                          decoration: InputDecoration(labelText: s.password),
                          validator: (value) =>
                              value != null &&
                                  value.isNotEmpty &&
                                  value.length <= 1024
                              ? null
                              : s.credentialsError,
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: busy ? null : _signIn,
                          child: Text(s.signIn),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        if (busy) const LinearProgressIndicator(),
        if (widget.state.issue != null)
          Semantics(
            liveRegion: true,
            child: Text(
              widget.state.issue == ClinicIssue.access
                  ? s.accessError
                  : s.signInError,
            ),
          ),
      ],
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
      if (state.loading) return const LinearProgressIndicator();
      if (snapshot == null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.readIssue == ClinicIssue.access
                  ? s.accessError
                  : s.loadError,
            ),
            TextButton(
              onPressed: context.read<QueueCubit>().reload,
              child: Text(s.retry),
            ),
          ],
        );
      }
      final staff = session.role == ClinicRole.staff;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                snapshot.cached ? Icons.cloud_off_outlined : Icons.sync,
                size: 19,
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  isDemo
                      ? s.localDemo
                      : snapshot.cached
                      ? s.cached
                      : s.live,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (staff) ...[
            Text(s.staffInfo),
            const SizedBox(height: 14),
            Text(
              s.activeTickets,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (state.saving) const LinearProgressIndicator(),
            if (state.writeIssue case final issue?) ...[
              Semantics(liveRegion: true, child: Text(writeProblem(s, issue))),
              const SizedBox(height: 10),
            ],
            if (snapshot.tickets.isEmpty) Text(s.emptyQueue),
            for (final ticket in snapshot.tickets)
              Padding(
                key: ValueKey(ticket.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: _DeskTicket(
                  ticket: ticket,
                  enabled: !sessionBusy && !state.saving && !snapshot.cached,
                ),
              ),
          ] else if (snapshot.tickets.firstOrNull case final ticket?)
            _PatientTicket(ticket: ticket, cached: snapshot.cached)
          else if (snapshot.cached)
            Text(s.waitingForSync)
          else ...[
            Text(s.noTicket, style: Theme.of(context).textTheme.titleLarge),
            Text(s.noTicketHelp),
          ],
        ],
      );
    },
  );
}

class _PatientTicket extends StatelessWidget {
  const _PatientTicket({required this.ticket, required this.cached});
  final QueueTicket ticket;
  final bool cached;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.yourTicket, style: theme.textTheme.titleMedium),
            Semantics(
              liveRegion: true,
              child: Wrap(
                spacing: 14,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    s.ticket(ticket.number),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  QueueBadge(ticket.status),
                ],
              ),
            ),
            if (!cached) ...[
              const SizedBox(height: 10),
              Text(switch (ticket.status) {
                TicketStatus.waiting => s.waitingHelp,
                TicketStatus.called => s.calledHelp,
                TicketStatus.deferred => s.deferredHelp,
                TicketStatus.completed => s.completedHelp,
              }),
            ],
            if (ticket.updatedAt case final time?) ...[
              const SizedBox(height: 10),
              Text(
                s.updated(
                  MaterialLocalizations.of(context)
                      .formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal())),
                ),
              ),
            ],
          ],
        ),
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
    final cubit = context.read<QueueCubit>();
    final actions = switch (ticket.status) {
      TicketStatus.waiting => [(TicketStatus.called, s.call)],
      TicketStatus.called => [
        (TicketStatus.deferred, s.defer),
        (TicketStatus.completed, s.complete),
      ],
      TicketStatus.deferred => [(TicketStatus.called, s.recall)],
      TicketStatus.completed => <(TicketStatus, String)>[],
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  s.ticket(ticket.number),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                QueueBadge(ticket.status),
              ],
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final (next, label) in actions)
                  OutlinedButton(
                    onPressed: enabled
                        ? () => cubit.advance(ticket, next)
                        : null,
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
