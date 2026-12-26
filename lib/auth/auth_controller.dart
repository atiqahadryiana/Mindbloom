import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'auth_user.dart';

enum AuthStatus { initializing, unauthenticated, authenticated }

class AuthController extends ChangeNotifier {
  AuthController(this._repository) {
    _subscription = _repository.authStateChanges().listen((user) {
      if (_isGuestSession && user == null) {
        return;
      }
      currentUser = user;
      status =
          user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _subscription;

  AuthStatus status = AuthStatus.initializing;
  AuthUser? currentUser;
  bool isSubmitting = false;
  bool _isGuestSession = false;
  String? errorMessage;

  bool get isCloudBacked => _repository.isCloudBacked;
  bool get isGuest => _isGuestSession || (currentUser?.isGuest ?? false);

  void continueAsGuest() {
    _isGuestSession = true;
    currentUser = const AuthUser(uid: 'guest-local', email: null, isGuest: true);
    status = AuthStatus.authenticated;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isGuestSession = false;
    return _submit(
      () => _repository.signInWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    _isGuestSession = false;
    return _submit(
      () => _repository.signUpWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  Future<void> signOut() async {
    if (_isGuestSession) {
      _isGuestSession = false;
      currentUser = null;
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    await _repository.signOut();
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    return _submit(() => _repository.sendPasswordResetEmail(email.trim()));
  }

  Future<bool> deleteAccount() async {
    if (_isGuestSession) {
      await signOut();
      return true;
    }
    return _submit(() async {
      await _repository.deleteAccount();
      currentUser = null;
      status = AuthStatus.unauthenticated;
    });
  }

  Future<bool> _submit(Future<void> Function() action) async {
    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (error) {
      errorMessage = _friendlyAuthError(error);
      return false;
    } catch (_) {
      errorMessage =
          'We could not complete that request. Please check your connection and try again.';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  String _friendlyAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or password does not look right. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Try signing in instead.';
      case 'weak-password':
        return 'Please use a stronger password with at least 8 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'requires-recent-login':
        return 'For your security, please sign out and sign in again before deleting your account.';
      case 'too-many-requests':
        return 'Too many attempts. Take a short break and try again.';
      case 'network-request-failed':
        return 'You seem to be offline. Please reconnect and try again.';
      default:
        return 'Something went wrong while completing that request. Please try again.';
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
