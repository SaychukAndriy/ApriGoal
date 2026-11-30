import '../l10n/app_localizations.dart';

/// Sentinel stored in bloc/cubit state; resolve in UI via [AppLocalizations].
const String kL10nLoadError = '__load_error__';

/// [StateError.message] for unauthenticated repository calls — localize in UI.
const String kUserNotAuthorizedCode = 'userNotAuthorized';

String? resolveCubitMessage(AppLocalizations l, String? message) {
  if (message == null) return null;
  if (message == kL10nLoadError) return l.loadErrorCheckInternet;
  return message;
}
