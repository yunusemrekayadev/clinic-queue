import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'clinic_app.dart';
import 'core/bootstrap.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LaunchClinic());
}

class LaunchClinic extends StatefulWidget {
  const LaunchClinic({super.key});

  @override
  State<LaunchClinic> createState() => _LaunchClinicState();
}

class _LaunchClinicState extends State<LaunchClinic> {
  late Future<GetIt> _startup = bootstrapClinic();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _startup,
    builder: (context, snapshot) {
      if (snapshot.data case final services?) {
        return ClinicApp(services: services);
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: clinicTheme(Brightness.light),
        darkTheme: clinicTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: snapshot.connectionState == ConnectionState.waiting
                ? const CircularProgressIndicator()
                : Builder(
                    builder: (context) {
                      final s = AppLocalizations.of(context)!;
                      final scheme = Theme.of(context).colorScheme;
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: scheme.errorContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.cloud_off_rounded,
                                size: 34,
                                color: scheme.onErrorContainer,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              s.configurationError,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () {
                                final next = bootstrapClinic();
                                setState(() {
                                  _startup = next;
                                });
                              },
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(s.retry),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      );
    },
  );
}
