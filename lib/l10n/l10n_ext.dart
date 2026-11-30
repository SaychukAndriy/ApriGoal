import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

extension L10nBuildContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

AppLocalizations l10nFor(Locale locale) => lookupAppLocalizations(locale);
