import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized error-to-message translator for network, auth, database, and
/// unexpected runtime failures across CiviSpeak.
class AppErrorHandler {
  const AppErrorHandler._();

  static const String networkMessage =
      'No internet connection. Please check your network and try again.';
  static const String timeoutMessage =
      'The request timed out. Please try again in a moment.';
  static const String databaseUnavailableMessage =
      'Unable to reach the database right now. Showing local data instead.';
  static const String permissionDeniedMessage =
      'You do not have permission to perform this action.';
  static const String genericMessage =
      'Something went wrong. Please try again.';

  static String friendlyMessage(Object error) {
    if (error is TimeoutException) {
      return timeoutMessage;
    }

    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'network-request-failed' => networkMessage,
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Invalid email or password. Please try again.',
        'email-already-in-use' =>
          'An account with this email already exists.',
        'invalid-email' => 'Please enter a valid email address.',
        'weak-password' =>
          'Please choose a stronger password (at least 6 characters).',
        'too-many-requests' =>
          'Too many attempts. Please wait a moment and try again.',
        'user-disabled' => 'This account has been disabled. Contact support.',
        _ => error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : 'Authentication failed. Please try again.',
      };
    }

    if (error is FirebaseException) {
      return switch (error.code) {
        'unavailable' => databaseUnavailableMessage,
        'permission-denied' => permissionDeniedMessage,
        'deadline-exceeded' => timeoutMessage,
        'not-found' => 'The requested record could not be found.',
        'already-exists' => 'This record already exists.',
        'resource-exhausted' =>
          'Service is temporarily busy. Please try again shortly.',
        _ => databaseUnavailableMessage,
      };
    }

    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('no internet') ||
        text.contains('network') ||
        text.contains('offline')) {
      return networkMessage;
    }
    if (text.contains('timeout') || text.contains('deadline')) {
      return timeoutMessage;
    }
    if (text.contains('permission-denied') || text.contains('unauthorized')) {
      return permissionDeniedMessage;
    }

    return genericMessage;
  }

  static void showErrorSnackBar(BuildContext context, Object error) {
    final message = friendlyMessage(error);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF991B1B),
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFFFFFFF),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
