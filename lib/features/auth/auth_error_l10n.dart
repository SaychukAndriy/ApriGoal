import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';

/// Maps a Firebase Auth error code to a localized message.
String localizeAuthErrorCode(AppLocalizations l, String code) {
  return localizeFirebaseAuthError(l, FirebaseAuthException(code: code));
}

/// Maps [AuthError] payload to a localized message for UI display.
String resolveAuthError(
  AppLocalizations l, {
  required String errorCode,
  String? fallback,
}) {
  if (errorCode == 'unknown' && fallback != null) {
    return l.unknownError(fallback);
  }
  if (errorCode == 'timeout-exceeded') {
    return l.timeoutExceeded;
  }
  if (errorCode == 'googleSignInCancelled') {
    return l.googleSignInCancelled;
  }
  return localizeAuthErrorCode(l, errorCode);
}

/// Maps Firebase Auth error codes to localized messages.
String localizeFirebaseAuthError(AppLocalizations l, FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return l.invalidEmailFormat;
    case 'user-disabled':
      return l.accountDisabled;
    case 'user-not-found':
      return l.userNotFound;
    case 'wrong-password':
      return l.wrongPassword;
    case 'email-already-in-use':
      return l.emailAlreadyInUse;
    case 'weak-password':
      return l.weakPassword;
    case 'too-many-requests':
      return l.tooManyRequests;
    case 'invalid-credential':
      return l.invalidCredential;
    case 'operation-not-allowed':
      return l.operationNotAllowed;
    case 'expired-action-code':
      return l.expiredActionCode;
    case 'invalid-action-code':
      return l.invalidActionCode;
    default:
      return e.message?.isNotEmpty == true
          ? e.message!
          : l.authErrorWithCode(e.code);
  }
}

String localizeSendEmailError(AppLocalizations l, String code) {
  switch (code) {
    case 'invalid-email':
      return l.invalidEmailFormat;
    case 'user-not-found':
      return l.userNotFound;
    case 'too-many-requests':
      return l.tooManyRequests;
    default:
      return l.sendEmailFailedWithCode(code);
  }
}

String localizeChangePasswordError(AppLocalizations l, String code) {
  switch (code) {
    case 'expired-action-code':
      return l.expiredActionCode;
    case 'invalid-action-code':
      return l.invalidActionCode;
    case 'weak-password':
      return l.weakPassword;
    default:
      return l.changePasswordFailedWithCode(code);
  }
}

String localizeUnknownAuthError(AppLocalizations l, Object error) {
  return l.unknownError(error.toString());
}
