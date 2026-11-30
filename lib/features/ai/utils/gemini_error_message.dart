import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';

/// Localized Gemini / network error message.
String geminiErrorMessage(
  dynamic error, {
  AppLocalizations? l10n,
  Locale? locale,
}) {
  final loc = l10n ?? l10nFor(locale ?? const Locale('uk'));
  final msg = error.toString().toLowerCase();
  if (msg.contains('quota') ||
      msg.contains('rate') ||
      msg.contains('resource exhausted')) {
    return loc.geminiErrorRateLimit;
  }
  if (msg.contains('network') ||
      msg.contains('connection') ||
      msg.contains('socket') ||
      msg.contains('failed host lookup')) {
    return loc.geminiErrorNoNetwork;
  }
  return loc.geminiErrorGeneric;
}

/// @deprecated Use [geminiErrorMessage] with [locale] or [l10n].
String geminiErrorUa(dynamic error) =>
    geminiErrorMessage(error, locale: const Locale('uk'));
