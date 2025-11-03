import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream de cambios de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Iniciar sesión con email y contraseña
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Actualizar último login
      await _firestore.collection('users').doc(credential.user!.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });

      return credential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Registrar usuario
  Future<UserCredential> createUserWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Crear perfil de usuario en Firestore
      final userModel = UserModel(
        uid: credential.user!.uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(userModel.toMap());

      // Actualizar display name
      await credential.user!.updateDisplayName(displayName);

      return credential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Iniciar sesión con Facebook
  Future<UserCredential?> signInWithFacebook() async {
    try {
      // Iniciar flujo de autenticación de Facebook
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        // Obtener token de acceso
        final AccessToken accessToken = result.accessToken!;

        // Crear credenciales de Firebase
        final credential = FacebookAuthProvider.credential(
          accessToken.tokenString,
        );

        // Iniciar sesión en Firebase
        final userCredential = await _auth.signInWithCredential(credential);

        // Crear o actualizar perfil de usuario en Firestore
        if (userCredential.user != null) {
          final userDoc = await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .get();

          if (!userDoc.exists) {
            // Obtener datos adicionales de Facebook
            final userData = await FacebookAuth.instance.getUserData();

            // Crear nuevo usuario
            final userModel = UserModel(
              uid: userCredential.user!.uid,
              email: userData['email'] ?? userCredential.user!.email ?? '',
              displayName:
                  userData['name'] ??
                  userCredential.user!.displayName ??
                  'Usuario',
              photoURL:
                  userData['picture']?['data']?['url'] ??
                  userCredential.user!.photoURL,
              createdAt: DateTime.now(),
            );

            await _firestore
                .collection('users')
                .doc(userCredential.user!.uid)
                .set(userModel.toMap());
          } else {
            // Actualizar último login
            await _firestore
                .collection('users')
                .doc(userCredential.user!.uid)
                .update({'lastLogin': FieldValue.serverTimestamp()});
          }
        }

        return userCredential;
      } else if (result.status == LoginStatus.cancelled) {
        // El usuario canceló el inicio de sesión
        return null;
      } else {
        throw Exception(
          'Error en el inicio de sesión con Facebook: ${result.message}',
        );
      }
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
    await FacebookAuth.instance.logOut();
  }

  // Restablecer contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Obtener datos del usuario
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener datos del usuario: $e');
    }
  }

  // Actualizar perfil del usuario
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      throw Exception('Error al actualizar perfil: $e');
    }
  }

  // Manejar errores de autenticación
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No se encontró usuario con este email.';
        case 'wrong-password':
          return 'Contraseña incorrecta.';
        case 'email-already-in-use':
          return 'Este email ya está registrado.';
        case 'weak-password':
          return 'La contraseña es muy débil.';
        case 'invalid-email':
          return 'Email inválido.';
        case 'user-disabled':
          return 'Usuario deshabilitado.';
        case 'too-many-requests':
          return 'Demasiados intentos. Intenta más tarde.';
        default:
          return 'Error de autenticación: ${error.message}';
      }
    }
    return 'Error inesperado: $error';
  }
}
