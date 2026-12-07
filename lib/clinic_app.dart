import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/queue/domain/clinic_repository.dart';
import 'features/queue/presentation/clinic_home.dart';
import 'features/queue/presentation/clinic_widgets.dart';
import 'features/queue/presentation/session_cubit.dart';
import 'features/queue/presentation/settings_page.dart';
import 'l10n/app_localizations.dart';

class ClinicApp extends StatefulWidget {
  const ClinicApp({required this.services, super.key});
  final GetIt services;

  @override
  State<ClinicApp> createState() => _ClinicAppState();
}

class _ClinicAppState extends State<ClinicApp> {
  final _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const ClinicHome()),
      GoRoute(path: '/settings', builder: (_, _) => const ClinicSettingsPage()),
    ],
    errorBuilder: (_, _) => const ClinicHome(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => PreferencesCubit(widget.services<Preferences>()),
      ),
      BlocProvider(
        create: (_) => SessionCubit(widget.services<ClinicRepository>()),
      ),
    ],
    child: BlocBuilder<PreferencesCubit, Preferences>(
      builder: (context, preferences) => MaterialApp.router(
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
        theme: clinicTheme(Brightness.light),
        darkTheme: clinicTheme(Brightness.dark),
        themeMode: preferences.theme,
        locale: Locale(preferences.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateTitle: (context) => context.strings.appTitle,
      ),
    ),
  );
}
