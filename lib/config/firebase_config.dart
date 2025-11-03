import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const firebaseConfig = {
    "apiKey": "AIzaSyCVm4NMIgjqetPjyjt3MAxQtfXTJ9yt6WE",
    "authDomain": "finanzas-4a728.firebaseapp.com",
    "projectId": "finanzas-4a728",
    "storageBucket": "finanzas-4a728.firebasestorage.app",
    "messagingSenderId": "362777244671",
    "appId": "1:362777244671:web:1f00c3343cb5776695edca",
    "measurementId": "G-TPFX942NZN",
  };

  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCVm4NMIgjqetPjyjt3MAxQtfXTJ9yt6WE",
        authDomain: "finanzas-4a728.firebaseapp.com",
        projectId: "finanzas-4a728",
        storageBucket: "finanzas-4a728.firebasestorage.app",
        messagingSenderId: "362777244671",
        appId: "1:362777244671:android:1f00c3343cb5776695edca",
        measurementId: "G-TPFX942NZN",
        // Android specific
        androidClientId: "362777244671-default.apps.googleusercontent.com",
      ),
    );
  }
}
