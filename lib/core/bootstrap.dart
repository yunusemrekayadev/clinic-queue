import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';

import '../features/queue/data/demo_clinic_repository.dart';
import '../features/queue/data/firestore_clinic_repository.dart';
import '../features/queue/domain/clinic_repository.dart';
import 'preferences.dart';

GetIt clinicServices(ClinicRepository repository, Preferences initial) =>
    GetIt.asNewInstance()
      ..registerSingleton<ClinicRepository>(repository)
      ..registerSingleton<Preferences>(initial);

Future<GetIt> bootstrapClinic() async {
  const mode = String.fromEnvironment('CLINIC_BACKEND', defaultValue: 'demo');
  final settings = await Preferences.load();
  if (mode == 'demo') return clinicServices(DemoClinicRepository(), settings);
  if (mode != 'firebase' && mode != 'emulator') {
    throw const ClinicException(ClinicIssue.storage);
  }

  const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const key = String.fromEnvironment('FIREBASE_API_KEY');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  final appId = Platform.isIOS
      ? const String.fromEnvironment('FIREBASE_IOS_APP_ID')
      : const String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  final emulator = mode == 'emulator';
  if (!emulator &&
      [project, key, sender, appId].any((value) => value.isEmpty)) {
    throw const ClinicException(ClinicIssue.storage);
  }

  final FirebaseApp app;
  if (Firebase.apps.isEmpty) {
    app = await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: emulator ? 'demo-clinic-queue-key' : key,
        appId: emulator
            ? '1:123456789:${Platform.isIOS ? 'ios' : 'android'}:0000000000000000'
            : appId,
        messagingSenderId: emulator ? '123456789' : sender,
        projectId: emulator ? 'demo-clinic-queue' : project,
      ),
    );
  } else {
    app = Firebase.app();
  }
  final auth = FirebaseAuth.instanceFor(app: app);
  final firestore = FirebaseFirestore.instanceFor(app: app);
  // Keep queue snapshots out of the persistent Firestore cache on shared phones.
  firestore.settings = const Settings(persistenceEnabled: false);
  if (emulator) {
    const configuredHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
    final host = configuredHost.isNotEmpty
        ? configuredHost
        : Platform.isAndroid
        ? '10.0.2.2'
        : '127.0.0.1';
    await auth.useAuthEmulator(host, 9099, automaticHostMapping: false);
    firestore.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
  }
  return clinicServices(FirestoreClinicRepository(auth, firestore), settings);
}
