import "package:cloud_firestore/cloud_firestore.dart";
import "package:do_math/model/user_model.dart";
import "package:firebase_auth/firebase_auth.dart";

//  Wrapper for Firebase"s raw string error codes. AuthController only has to catch these ones instead.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthService(this._auth, this._db);

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  String _toSyntheticEmail(String username) {
    return "${username.trim().toLowerCase()}@domath.edu";
  }

  Future<User> signUp({required String username, required String password,}) async {
    UserCredential? credential;

    try {
      final trimmedUsername = username.trim();

      credential = await _auth.createUserWithEmailAndPassword(
        email: _toSyntheticEmail(trimmedUsername),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthException("Account creation failed. Please try again.");
      }

      await user.updateDisplayName(trimmedUsername);

      final newUser = UserModel(
        userID: user.uid,
        username: trimmedUsername,
        totalScore: 0,
        categoryScores: const {
          'algebra': 0,
          'geometry': 0,
          'probability': 0,
        },
        weeklyScore: 0,
        weeklyCategoricalScores: const {
          'algebra': 0,
          'geometry': 0,
          'probability': 0,
        },
        topicElo: const {
          'algebra': 0,
          'geometry': 0,
          'probability': 0,
        },
        peakElo: const {
          'algebra': 0,
          'geometry': 0,
          'probability': 0,
        },
        runningAccuracy: const {
          'algebra': 0.0,
          'geometry': 0.0,
          'probability': 0.0,
        },
        topicMastery: const {
          'algebra': 0.0,
          'geometry': 0.0,
          'probability': 0.0,
        },
        currentStreak: 0,
        lastPlayedDate: null,
      );

      await _db.collection('users').doc(user.uid).set(newUser.toFirestore());

      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      await _rollbackUser(credential?.user);
      if (e.code == "permission-denied") {
        throw const AuthException("Database permission denied. Check Firestore security rules.");
      }
      throw const AuthException("Failed to create user profile. Please try again.");
    } catch (e) {
      await _rollbackUser(credential?.user);
      if (e is AuthException) rethrow;
      throw const AuthException("Something went wrong. Please try again.");
    }
  }

  Future<User> signIn({required String username, required String password,}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _toSyntheticEmail(username),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthException("Sign in failed. Please try again.");
      }

      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const AuthException("Something went wrong. Please try again.");
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> _rollbackUser(User? user) async {
    if (user == null) return;
    try {
      await user.delete();
    } catch (_) {}
  }

  AuthException _mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case "invalid-credential":
      case "user-not-found":
      case "wrong-password":
        return const AuthException("Invalid username or password.");
      case "email-already-in-use":
        return const AuthException("That username is already taken.");
      case "invalid-email":
        return const AuthException("Username can only contain letters, numbers, '.', '_', or '-'.",);
      case "weak-password":
        return const AuthException("Password must be at least 6 characters.");
      case "user-disabled":
        return const AuthException("This account has been disabled.");
      case "too-many-requests":
        return const AuthException("Too many attempts. Please try again later.");
      case "network-request-failed":
        return const AuthException("No internet connection. Check your network and try again.",);
      case "operation-not-allowed":
        return const AuthException("Email/password sign-in is not enabled in Firebase Console.",);
      default:
        return const AuthException("Authentication failed. Please try again.");
    }
  }
}