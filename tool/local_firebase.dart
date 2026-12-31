import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Points Firebase at the emulators on the computer, which the device reaches
/// after `adb reverse tcp:8080 tcp:8080` and `adb reverse tcp:9099 tcp:9099`.
Future<void> useLocalFirebase() async {
  await FirebaseAuth.instance.useAuthEmulator(
    'localhost',
    9099,
    automaticHostMapping: false,
  );
  FirebaseFirestore.instance.useFirestoreEmulator(
    'localhost',
    8080,
    automaticHostMapping: false,
  );
}
