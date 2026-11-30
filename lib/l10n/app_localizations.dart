import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @navJournal.
  ///
  /// In uk, this message translates to:
  /// **'Щоденник'**
  String get navJournal;

  /// No description provided for @navProgress.
  ///
  /// In uk, this message translates to:
  /// **'Прогрес'**
  String get navProgress;

  /// No description provided for @navRecipes.
  ///
  /// In uk, this message translates to:
  /// **'Рецепти'**
  String get navRecipes;

  /// No description provided for @navProfile.
  ///
  /// In uk, this message translates to:
  /// **'Профіль'**
  String get navProfile;

  /// No description provided for @settingsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Налаштування'**
  String get settingsTitle;

  /// No description provided for @messagesCard.
  ///
  /// In uk, this message translates to:
  /// **'Повідомлення'**
  String get messagesCard;

  /// No description provided for @tipsCard.
  ///
  /// In uk, this message translates to:
  /// **'Поради'**
  String get tipsCard;

  /// No description provided for @supportServiceFullWidth.
  ///
  /// In uk, this message translates to:
  /// **'ℹ️ Довідкова служба'**
  String get supportServiceFullWidth;

  /// No description provided for @supportDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Довідкова служба'**
  String get supportDialogTitle;

  /// No description provided for @supportDialogBody.
  ///
  /// In uk, this message translates to:
  /// **'Зв\'яжіться з підтримкою через email у застосунку або на сайті. Ми відповімо протягом робочого дня.'**
  String get supportDialogBody;

  /// No description provided for @ok.
  ///
  /// In uk, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @sectionSettings.
  ///
  /// In uk, this message translates to:
  /// **'Налаштування'**
  String get sectionSettings;

  /// No description provided for @sectionAccount.
  ///
  /// In uk, this message translates to:
  /// **'Акаунт'**
  String get sectionAccount;

  /// No description provided for @tileProfileTitle.
  ///
  /// In uk, this message translates to:
  /// **'Профіль'**
  String get tileProfileTitle;

  /// No description provided for @tileProfileSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Електронна адреса, зміна пароля, інфо…'**
  String get tileProfileSubtitle;

  /// No description provided for @tileGoalsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Ціль і параметри'**
  String get tileGoalsTitle;

  /// No description provided for @tileGoalsSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Стать, рік народження, ціль, цільова вага'**
  String get tileGoalsSubtitle;

  /// No description provided for @tileNotificationsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Поради та сповіщення'**
  String get tileNotificationsTitle;

  /// No description provided for @tileNotificationsSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Поради в раціоні, сповіщення'**
  String get tileNotificationsSubtitle;

  /// No description provided for @tileCustomSettingsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Власні налаштування'**
  String get tileCustomSettingsTitle;

  /// No description provided for @tileCustomSettingsSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Добова норма калорій, питний режим, б…'**
  String get tileCustomSettingsSubtitle;

  /// No description provided for @tileAppTitle.
  ///
  /// In uk, this message translates to:
  /// **'Застосунок'**
  String get tileAppTitle;

  /// No description provided for @tileAppSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Вигляд і мова'**
  String get tileAppSubtitle;

  /// No description provided for @signOut.
  ///
  /// In uk, this message translates to:
  /// **'Вийти'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In uk, this message translates to:
  /// **'Видалити акаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In uk, this message translates to:
  /// **'Видалити акаунт?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In uk, this message translates to:
  /// **'Усі дані профілю будуть видалені. Цю дію не можна скасувати.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In uk, this message translates to:
  /// **'Скасувати'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In uk, this message translates to:
  /// **'Видалити'**
  String get delete;

  /// No description provided for @deleteAccountFailedPrefix.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося видалити акаунт:'**
  String get deleteAccountFailedPrefix;

  /// No description provided for @deleteAccountFailedSuffix.
  ///
  /// In uk, this message translates to:
  /// **'Спробуйте вийти й увійти знову, якщо минуло багато часу.'**
  String get deleteAccountFailedSuffix;

  /// No description provided for @inboxTitle.
  ///
  /// In uk, this message translates to:
  /// **'Повідомлення'**
  String get inboxTitle;

  /// No description provided for @inboxPlaceholder.
  ///
  /// In uk, this message translates to:
  /// **'Тут з\'являтимуться повідомлення від ApriGoal.'**
  String get inboxPlaceholder;

  /// No description provided for @tipsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Поради'**
  String get tipsTitle;

  /// No description provided for @tipsPlaceholder.
  ///
  /// In uk, this message translates to:
  /// **'Короткі поради щодо раціону та руху з\'являться тут.'**
  String get tipsPlaceholder;

  /// No description provided for @appAppearanceTitle.
  ///
  /// In uk, this message translates to:
  /// **'Застосунок'**
  String get appAppearanceTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In uk, this message translates to:
  /// **'Мова інтерфейсу'**
  String get languageSectionTitle;

  /// No description provided for @languageUkrainian.
  ///
  /// In uk, this message translates to:
  /// **'Українська'**
  String get languageUkrainian;

  /// No description provided for @languageEnglish.
  ///
  /// In uk, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @accountDisabled.
  ///
  /// In uk, this message translates to:
  /// **'Обліковий запис вимкнено.'**
  String get accountDisabled;

  /// No description provided for @activityHighSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Інтенсивні тренування 6–7 разів на тиждень.'**
  String get activityHighSubtitle;

  /// No description provided for @activityHighTitle.
  ///
  /// In uk, this message translates to:
  /// **'Активний'**
  String get activityHighTitle;

  /// No description provided for @activityLightSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Прогулянки, легкі тренування 1–3 рази на тиждень.'**
  String get activityLightSubtitle;

  /// No description provided for @activityLightTitle.
  ///
  /// In uk, this message translates to:
  /// **'Легкий'**
  String get activityLightTitle;

  /// No description provided for @activityModerateSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Тренування 3–5 разів на тиждень.'**
  String get activityModerateSubtitle;

  /// No description provided for @activityModerateTitle.
  ///
  /// In uk, this message translates to:
  /// **'Помірний'**
  String get activityModerateTitle;

  /// No description provided for @activitySedentarySubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Офіс, тренувань мало або немає.'**
  String get activitySedentarySubtitle;

  /// No description provided for @activitySedentaryTitle.
  ///
  /// In uk, this message translates to:
  /// **'Сидячий'**
  String get activitySedentaryTitle;

  /// No description provided for @activityStepSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'В середньому — окремі сплески врахуємо потім.'**
  String get activityStepSubtitle;

  /// No description provided for @activityStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'Який ваш типовий тиждень?'**
  String get activityStepTitle;

  /// No description provided for @activityVeryHighSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Двічі на день або фізична робота.'**
  String get activityVeryHighSubtitle;

  /// No description provided for @activityVeryHighTitle.
  ///
  /// In uk, this message translates to:
  /// **'Спортивний'**
  String get activityVeryHighTitle;

  /// No description provided for @alreadyRegistered.
  ///
  /// In uk, this message translates to:
  /// **'Вже зареєстровані? '**
  String get alreadyRegistered;

  /// No description provided for @apriIntroHeader.
  ///
  /// In uk, this message translates to:
  /// **'ЗНАЙОМСТВО З APRI · {current} / {total}'**
  String apriIntroHeader(String current, String total);

  /// No description provided for @apriIntroSlide1Body.
  ///
  /// In uk, this message translates to:
  /// **'Скажіть Apri, що ви їли. Вона знайде продукт, уточнить грами і запише в потрібний прийом їжі — у день, що зараз відкритий у щоденнику.'**
  String get apriIntroSlide1Body;

  /// No description provided for @apriIntroSlide1Example1.
  ///
  /// In uk, this message translates to:
  /// **'зʼїла дві скибки хліба з авокадо і еспресо'**
  String get apriIntroSlide1Example1;

  /// No description provided for @apriIntroSlide1Example2.
  ///
  /// In uk, this message translates to:
  /// **'скопіюй вчорашній обід на сьогодні'**
  String get apriIntroSlide1Example2;

  /// No description provided for @apriIntroSlide1Title.
  ///
  /// In uk, this message translates to:
  /// **'Голос або текст — пишіть як людині'**
  String get apriIntroSlide1Title;

  /// No description provided for @apriIntroSlide2Body.
  ///
  /// In uk, this message translates to:
  /// **'Apri ловить штрих-код автоматично. Для тарілки чи етикетки натисніть кнопку знімки.'**
  String get apriIntroSlide2Body;

  /// No description provided for @apriIntroSlide2Example1.
  ///
  /// In uk, this message translates to:
  /// **'штрих-код шоколадки'**
  String get apriIntroSlide2Example1;

  /// No description provided for @apriIntroSlide2Example2.
  ///
  /// In uk, this message translates to:
  /// **'фото тарілки борщу'**
  String get apriIntroSlide2Example2;

  /// No description provided for @apriIntroSlide2Example3.
  ///
  /// In uk, this message translates to:
  /// **'фото етикетки йогурту'**
  String get apriIntroSlide2Example3;

  /// No description provided for @apriIntroSlide2Title.
  ///
  /// In uk, this message translates to:
  /// **'Камера — тарілка, етикетка або штрих-код'**
  String get apriIntroSlide2Title;

  /// No description provided for @apriIntroSlide3Body.
  ///
  /// In uk, this message translates to:
  /// **'Apri збереже ваш рецепт борщу, додасть склянку води чи зафіксує ранкову вагу — просто скажіть або напишіть.'**
  String get apriIntroSlide3Body;

  /// No description provided for @apriIntroSlide3Example1.
  ///
  /// In uk, this message translates to:
  /// **'створи рецепт борщу: 500 г буряка, 300 г капусти…'**
  String get apriIntroSlide3Example1;

  /// No description provided for @apriIntroSlide3Example2.
  ///
  /// In uk, this message translates to:
  /// **'склянка води'**
  String get apriIntroSlide3Example2;

  /// No description provided for @apriIntroSlide3Example3.
  ///
  /// In uk, this message translates to:
  /// **'вранці зважився — 65.3 кг'**
  String get apriIntroSlide3Example3;

  /// No description provided for @apriIntroSlide3Title.
  ///
  /// In uk, this message translates to:
  /// **'Не лише їжа — рецепти, вода, заміри'**
  String get apriIntroSlide3Title;

  /// No description provided for @apriIntroSlide4Body.
  ///
  /// In uk, this message translates to:
  /// **'Якщо ви нещодавно записали «борщ зі свининою» 250 г, наступного разу достатньо написати просто «борщ» — Apri візьме той самий варіант.'**
  String get apriIntroSlide4Body;

  /// No description provided for @apriIntroSlide4Example1.
  ///
  /// In uk, this message translates to:
  /// **'вівсянка'**
  String get apriIntroSlide4Example1;

  /// No description provided for @apriIntroSlide4Example2.
  ///
  /// In uk, this message translates to:
  /// **'знов борщ'**
  String get apriIntroSlide4Example2;

  /// No description provided for @apriIntroSlide4Title.
  ///
  /// In uk, this message translates to:
  /// **'Памʼять щоденника — знає ваші звички'**
  String get apriIntroSlide4Title;

  /// No description provided for @apriIntroSlide5Badge.
  ///
  /// In uk, this message translates to:
  /// **'⭐ PREMIUM'**
  String get apriIntroSlide5Badge;

  /// No description provided for @apriIntroSlide5Body.
  ///
  /// In uk, this message translates to:
  /// **'Окрім білків, жирів і вуглеводів рахуються клітковина, цукри, натрій і насичені жири.'**
  String get apriIntroSlide5Body;

  /// No description provided for @apriIntroSlide5Example1.
  ///
  /// In uk, this message translates to:
  /// **'скільки клітковини в борщі?'**
  String get apriIntroSlide5Example1;

  /// No description provided for @apriIntroSlide5Example2.
  ///
  /// In uk, this message translates to:
  /// **'цукри в моєму сніданку'**
  String get apriIntroSlide5Example2;

  /// No description provided for @apriIntroSlide5Title.
  ///
  /// In uk, this message translates to:
  /// **'Не лише калорії — клітковина, цукри, натрій'**
  String get apriIntroSlide5Title;

  /// No description provided for @apriIntroSlide6Badge.
  ///
  /// In uk, this message translates to:
  /// **'👑 MAX'**
  String get apriIntroSlide6Badge;

  /// No description provided for @apriIntroSlide6Body.
  ///
  /// In uk, this message translates to:
  /// **'Розкажіть Apri про алергії, дієту або стани здоровʼя — вона памʼятатиме між сесіями і адаптуватиме поради.'**
  String get apriIntroSlide6Body;

  /// No description provided for @apriIntroSlide6Example1.
  ///
  /// In uk, this message translates to:
  /// **'запамʼятай, я вегетаріанка'**
  String get apriIntroSlide6Example1;

  /// No description provided for @apriIntroSlide6Example2.
  ///
  /// In uk, this message translates to:
  /// **'запамʼятай, у мене алергія на арахіс'**
  String get apriIntroSlide6Example2;

  /// No description provided for @apriIntroSlide6Title.
  ///
  /// In uk, this message translates to:
  /// **'Постійна памʼять'**
  String get apriIntroSlide6Title;

  /// No description provided for @apriIntroSlide7Body.
  ///
  /// In uk, this message translates to:
  /// **'Починайте з будь-чого — запишіть перший прийом їжі або просто привітайтесь.'**
  String get apriIntroSlide7Body;

  /// No description provided for @apriIntroSlide7Title.
  ///
  /// In uk, this message translates to:
  /// **'Готово! Apri чекає на вас.'**
  String get apriIntroSlide7Title;

  /// No description provided for @authErrorWithCode.
  ///
  /// In uk, this message translates to:
  /// **'Помилка авторизації ({code})'**
  String authErrorWithCode(String code);

  /// No description provided for @back.
  ///
  /// In uk, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @backToSignIn.
  ///
  /// In uk, this message translates to:
  /// **'Повернутись до входу'**
  String get backToSignIn;

  /// No description provided for @begin.
  ///
  /// In uk, this message translates to:
  /// **'Почати'**
  String get begin;

  /// No description provided for @birthDateStepSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Потрібна для точнішої оцінки метаболізму.'**
  String get birthDateStepSubtitle;

  /// No description provided for @birthDateStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'Дата народження'**
  String get birthDateStepTitle;

  /// No description provided for @bmrTdeeLine.
  ///
  /// In uk, this message translates to:
  /// **'BMR: {bmr} ккал · TDEE ≈ {tdee} ккал'**
  String bmrTdeeLine(String bmr, String tdee);

  /// No description provided for @calculatingSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Обчислюємо BMR та добову ціль'**
  String get calculatingSubtitle;

  /// No description provided for @calculatingTitle.
  ///
  /// In uk, this message translates to:
  /// **'Розраховуємо план'**
  String get calculatingTitle;

  /// No description provided for @changePasswordFailedRetry.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося змінити пароль. Спробуйте ще раз.'**
  String get changePasswordFailedRetry;

  /// No description provided for @changePasswordFailedWithCode.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося змінити пароль ({code})'**
  String changePasswordFailedWithCode(String code);

  /// No description provided for @currentWeightDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Поточна вага (кг)'**
  String get currentWeightDialogTitle;

  /// No description provided for @dailyTargetLabel.
  ///
  /// In uk, this message translates to:
  /// **'ДЕННА ЦІЛЬ'**
  String get dailyTargetLabel;

  /// No description provided for @datePlaceholder.
  ///
  /// In uk, this message translates to:
  /// **'дд.мм.рррр'**
  String get datePlaceholder;

  /// No description provided for @done.
  ///
  /// In uk, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In uk, this message translates to:
  /// **'Цей email уже зареєстровано.'**
  String get emailAlreadyInUse;

  /// No description provided for @emailNotVerifiedYet.
  ///
  /// In uk, this message translates to:
  /// **'Email ще не підтверджено. Перевірте пошту та спробуйте знову.'**
  String get emailNotVerifiedYet;

  /// No description provided for @emailSentBody.
  ///
  /// In uk, this message translates to:
  /// **'Перевірте {email}\nта перейдіть за посиланням'**
  String emailSentBody(String email);

  /// No description provided for @emailSentTitle.
  ///
  /// In uk, this message translates to:
  /// **'Лист надіслано!'**
  String get emailSentTitle;

  /// No description provided for @enterEmail.
  ///
  /// In uk, this message translates to:
  /// **'Введіть електронну пошту.'**
  String get enterEmail;

  /// No description provided for @enterName.
  ///
  /// In uk, this message translates to:
  /// **'Введіть ім\'я.'**
  String get enterName;

  /// No description provided for @enterValidEmail.
  ///
  /// In uk, this message translates to:
  /// **'Введіть коректну електронну пошту'**
  String get enterValidEmail;

  /// No description provided for @expiredActionCode.
  ///
  /// In uk, this message translates to:
  /// **'Посилання застаріло. Запросіть новий лист.'**
  String get expiredActionCode;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In uk, this message translates to:
  /// **'Забули?'**
  String get forgotPasswordLink;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Введіть email і ми надішлемо посилання для скидання'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In uk, this message translates to:
  /// **'Забули пароль?'**
  String get forgotPasswordTitle;

  /// No description provided for @fromWeight.
  ///
  /// In uk, this message translates to:
  /// **'від {weight} кг'**
  String fromWeight(String weight);

  /// No description provided for @genderFemale.
  ///
  /// In uk, this message translates to:
  /// **'Жіноча'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In uk, this message translates to:
  /// **'Чоловіча'**
  String get genderMale;

  /// No description provided for @genderStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'Стать'**
  String get genderStepTitle;

  /// No description provided for @genericErrorWithCode.
  ///
  /// In uk, this message translates to:
  /// **'Помилка ({code})'**
  String genericErrorWithCode(String code);

  /// No description provided for @goToJournal.
  ///
  /// In uk, this message translates to:
  /// **'Перейти у щоденник'**
  String get goToJournal;

  /// No description provided for @goalGainSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Контрольований профіцит для рекомпозиції.'**
  String get goalGainSubtitle;

  /// No description provided for @goalGainTitle.
  ///
  /// In uk, this message translates to:
  /// **'Набрати вагу'**
  String get goalGainTitle;

  /// No description provided for @goalLoseSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Помірний дефіцит. Стабільно й без виснаження.'**
  String get goalLoseSubtitle;

  /// No description provided for @goalLoseTitle.
  ///
  /// In uk, this message translates to:
  /// **'Схуднути'**
  String get goalLoseTitle;

  /// No description provided for @goalMaintainSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Їсти на підтримку. Слідкувати — щоб бути в курсі.'**
  String get goalMaintainSubtitle;

  /// No description provided for @goalMaintainTitle.
  ///
  /// In uk, this message translates to:
  /// **'Утримати вагу'**
  String get goalMaintainTitle;

  /// No description provided for @goalStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'Яка у вас основна ціль?'**
  String get goalStepTitle;

  /// No description provided for @heightDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Зріст (см)'**
  String get heightDialogTitle;

  /// No description provided for @heightWeightStepSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Постав свої числа. Зміни ваги фіксуватимеш у щоденнику.'**
  String get heightWeightStepSubtitle;

  /// No description provided for @heightWeightStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'Зріст і поточна вага'**
  String get heightWeightStepTitle;

  /// No description provided for @iVerified.
  ///
  /// In uk, this message translates to:
  /// **'Я підтвердив'**
  String get iVerified;

  /// No description provided for @invalidActionCode.
  ///
  /// In uk, this message translates to:
  /// **'Невірне або вже використане посилання.'**
  String get invalidActionCode;

  /// No description provided for @invalidCredential.
  ///
  /// In uk, this message translates to:
  /// **'Невірні облікові дані.'**
  String get invalidCredential;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In uk, this message translates to:
  /// **'Невірний формат email.'**
  String get invalidEmailFormat;

  /// No description provided for @invalidResetLink.
  ///
  /// In uk, this message translates to:
  /// **'Невірне посилання для скидання пароля.'**
  String get invalidResetLink;

  /// No description provided for @labelConfirmPassword.
  ///
  /// In uk, this message translates to:
  /// **'ПІДТВЕРДИТИ ПАРОЛЬ'**
  String get labelConfirmPassword;

  /// No description provided for @labelCurrentWeight.
  ///
  /// In uk, this message translates to:
  /// **'ПОТОЧНА ВАГА'**
  String get labelCurrentWeight;

  /// No description provided for @labelEmail.
  ///
  /// In uk, this message translates to:
  /// **'ЕЛЕКТРОННА ПОШТА'**
  String get labelEmail;

  /// No description provided for @labelHeight.
  ///
  /// In uk, this message translates to:
  /// **'ЗРІСТ'**
  String get labelHeight;

  /// No description provided for @labelName.
  ///
  /// In uk, this message translates to:
  /// **'ІМ\'Я'**
  String get labelName;

  /// No description provided for @labelNewPassword.
  ///
  /// In uk, this message translates to:
  /// **'НОВИЙ ПАРОЛЬ'**
  String get labelNewPassword;

  /// No description provided for @labelPassword.
  ///
  /// In uk, this message translates to:
  /// **'ПАРОЛЬ'**
  String get labelPassword;

  /// No description provided for @landingBenefit1Subtitle.
  ///
  /// In uk, this message translates to:
  /// **'Числа — з фізіології, а не з фітнес-фольклору.'**
  String get landingBenefit1Subtitle;

  /// No description provided for @landingBenefit1Title.
  ///
  /// In uk, this message translates to:
  /// **'Наукова база'**
  String get landingBenefit1Title;

  /// No description provided for @landingBenefit2Subtitle.
  ///
  /// In uk, this message translates to:
  /// **'Записуй їжу текстом — Apri розбереться зі всім.'**
  String get landingBenefit2Subtitle;

  /// No description provided for @landingBenefit2Title.
  ///
  /// In uk, this message translates to:
  /// **'Apri — твій AI асистент'**
  String get landingBenefit2Title;

  /// No description provided for @landingBenefit3Subtitle.
  ///
  /// In uk, this message translates to:
  /// **'Схуднути, утримати, набрати — змінюйте мету коли потрібно.'**
  String get landingBenefit3Subtitle;

  /// No description provided for @landingBenefit3Title.
  ///
  /// In uk, this message translates to:
  /// **'Твій темп'**
  String get landingBenefit3Title;

  /// No description provided for @landingFooter.
  ///
  /// In uk, this message translates to:
  /// **'Близько 2 хвилин · будь-який крок можна пропустити · все можна змінити пізніше'**
  String get landingFooter;

  /// No description provided for @landingRibbon.
  ///
  /// In uk, this message translates to:
  /// **'ДВІ ХВИЛИНИ · НІЧОГО ЗАЙВОГО'**
  String get landingRibbon;

  /// No description provided for @landingTagline.
  ///
  /// In uk, this message translates to:
  /// **'AI-компаньйон який відкриває твій шлях до здоров\'я.\nНалаштуємо під тебе.'**
  String get landingTagline;

  /// No description provided for @landingWelcomePrefix.
  ///
  /// In uk, this message translates to:
  /// **'Ласкаво просимо в'**
  String get landingWelcomePrefix;

  /// No description provided for @loginSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Продовжимо з того ж місця.'**
  String get loginSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In uk, this message translates to:
  /// **'З поверненням'**
  String get loginTitle;

  /// No description provided for @macroCarbs.
  ///
  /// In uk, this message translates to:
  /// **'ВУГЛ'**
  String get macroCarbs;

  /// No description provided for @macroFat.
  ///
  /// In uk, this message translates to:
  /// **'ЖИР'**
  String get macroFat;

  /// No description provided for @macroGrams.
  ///
  /// In uk, this message translates to:
  /// **'{grams}г'**
  String macroGrams(String grams);

  /// No description provided for @macroProtein.
  ///
  /// In uk, this message translates to:
  /// **'БІЛ'**
  String get macroProtein;

  /// No description provided for @meetApri.
  ///
  /// In uk, this message translates to:
  /// **'Знайомство з Apri →'**
  String get meetApri;

  /// No description provided for @nameMinLength.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я має містити щонайменше 2 символи'**
  String get nameMinLength;

  /// No description provided for @nameTooLong.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я занадто довге'**
  String get nameTooLong;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Придумайте новий пароль для вашого акаунту'**
  String get newPasswordSubtitle;

  /// No description provided for @newPasswordTitle.
  ///
  /// In uk, this message translates to:
  /// **'Новий пароль'**
  String get newPasswordTitle;

  /// No description provided for @next.
  ///
  /// In uk, this message translates to:
  /// **'Далі ›'**
  String get next;

  /// No description provided for @nextShort.
  ///
  /// In uk, this message translates to:
  /// **'Далі'**
  String get nextShort;

  /// No description provided for @noAccount.
  ///
  /// In uk, this message translates to:
  /// **'Немає акаунту? '**
  String get noAccount;

  /// No description provided for @noArguments.
  ///
  /// In uk, this message translates to:
  /// **'Немає аргументів'**
  String get noArguments;

  /// No description provided for @noProductData.
  ///
  /// In uk, this message translates to:
  /// **'Немає даних продукту'**
  String get noProductData;

  /// No description provided for @operationNotAllowed.
  ///
  /// In uk, this message translates to:
  /// **'Цей спосіб входу вимкнено в консолі Firebase.'**
  String get operationNotAllowed;

  /// No description provided for @orDivider.
  ///
  /// In uk, this message translates to:
  /// **'АБО'**
  String get orDivider;

  /// No description provided for @passwordMinLength.
  ///
  /// In uk, this message translates to:
  /// **'Пароль має містити щонайменше 6 символів.'**
  String get passwordMinLength;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In uk, this message translates to:
  /// **'Пароль успішно оновлено'**
  String get passwordResetSuccess;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In uk, this message translates to:
  /// **'Паролі не збігаються.'**
  String get passwordsDoNotMatch;

  /// No description provided for @recommendedOption.
  ///
  /// In uk, this message translates to:
  /// **'Рекомендований варіант'**
  String get recommendedOption;

  /// No description provided for @refreshStatusFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося оновити статус. Спробуйте ще раз.'**
  String get refreshStatusFailed;

  /// No description provided for @registerSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Хвилина — і твій щоденник готовий.'**
  String get registerSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In uk, this message translates to:
  /// **'Почнімо'**
  String get registerTitle;

  /// No description provided for @rememberMe.
  ///
  /// In uk, this message translates to:
  /// **'Запам\'ятати мене'**
  String get rememberMe;

  /// No description provided for @resend.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати ще раз'**
  String get resend;

  /// No description provided for @resendWithCooldown.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати ще раз ({seconds}с)'**
  String resendWithCooldown(String seconds);

  /// No description provided for @resultEyebrow.
  ///
  /// In uk, this message translates to:
  /// **'+ ВАШІ ЧИСЛА'**
  String get resultEyebrow;

  /// No description provided for @resultFooter.
  ///
  /// In uk, this message translates to:
  /// **'Це стартові числа. Підлаштуємо їх після першого тижня — за відгуками та щоденником.'**
  String get resultFooter;

  /// No description provided for @resultGoalGainSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Додамо збалансований надлишок енергії для набору.'**
  String get resultGoalGainSubtitle;

  /// No description provided for @resultGoalLoseSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Побудуємо день навколо легкого дефіциту калорій — без різких обмежень.'**
  String get resultGoalLoseSubtitle;

  /// No description provided for @resultGoalMaintainSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Триматимемо поточну вагу з ясним орієнтиром щодня.'**
  String get resultGoalMaintainSubtitle;

  /// No description provided for @resultTitle.
  ///
  /// In uk, this message translates to:
  /// **'Ось ваш денний план.'**
  String get resultTitle;

  /// No description provided for @save.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get save;

  /// No description provided for @send.
  ///
  /// In uk, this message translates to:
  /// **'Надіслати'**
  String get send;

  /// No description provided for @sendEmailFailedRetry.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося надіслати лист. Спробуйте ще раз.'**
  String get sendEmailFailedRetry;

  /// No description provided for @sendEmailFailedWithCode.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося надіслати лист ({code})'**
  String sendEmailFailedWithCode(String code);

  /// No description provided for @sendVerificationFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося надіслати лист. Спробуйте пізніше.'**
  String get sendVerificationFailed;

  /// No description provided for @signIn.
  ///
  /// In uk, this message translates to:
  /// **'Увійти'**
  String get signIn;

  /// No description provided for @signInWithGoogle.
  ///
  /// In uk, this message translates to:
  /// **'Увійти через Google'**
  String get signInWithGoogle;

  /// No description provided for @signUp.
  ///
  /// In uk, this message translates to:
  /// **'Зареєструватися'**
  String get signUp;

  /// No description provided for @targetWeightDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Цільова вага (кг)'**
  String get targetWeightDialogTitle;

  /// No description provided for @targetWeightStepSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Цільова вага. Реалістично — краще, ніж швидко.'**
  String get targetWeightStepSubtitle;

  /// No description provided for @targetWeightStepTitle.
  ///
  /// In uk, this message translates to:
  /// **'До якої ваги йдемо?'**
  String get targetWeightStepTitle;

  /// No description provided for @timeoutExceeded.
  ///
  /// In uk, this message translates to:
  /// **'Час очікування вичерпано'**
  String get timeoutExceeded;

  /// No description provided for @tooManyRequests.
  ///
  /// In uk, this message translates to:
  /// **'Забагато спроб. Спробуйте пізніше.'**
  String get tooManyRequests;

  /// No description provided for @unitCm.
  ///
  /// In uk, this message translates to:
  /// **'см'**
  String get unitCm;

  /// No description provided for @unitKcal.
  ///
  /// In uk, this message translates to:
  /// **' ккал'**
  String get unitKcal;

  /// No description provided for @unitKg.
  ///
  /// In uk, this message translates to:
  /// **'кг'**
  String get unitKg;

  /// No description provided for @unknownError.
  ///
  /// In uk, this message translates to:
  /// **'Невідома помилка: {error}'**
  String unknownError(String error);

  /// No description provided for @userNotFound.
  ///
  /// In uk, this message translates to:
  /// **'Користувача з таким email не знайдено.'**
  String get userNotFound;

  /// No description provided for @verificationEmailResent.
  ///
  /// In uk, this message translates to:
  /// **'Лист підтвердження надіслано повторно.'**
  String get verificationEmailResent;

  /// No description provided for @verifyEmailBodyNoEmail.
  ///
  /// In uk, this message translates to:
  /// **'Ми надіслали лист на вашу пошту. Відкрийте посилання в листі, потім натисніть «Я підтвердив».'**
  String get verifyEmailBodyNoEmail;

  /// No description provided for @verifyEmailBodyWithEmail.
  ///
  /// In uk, this message translates to:
  /// **'Ми надіслали лист на {email}. Відкрийте посилання в листі, потім натисніть «Я підтвердив».'**
  String verifyEmailBodyWithEmail(String email);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In uk, this message translates to:
  /// **'Підтвердіть email'**
  String get verifyEmailTitle;

  /// No description provided for @weakPassword.
  ///
  /// In uk, this message translates to:
  /// **'Пароль занадто слабкий (мін. 6 символів).'**
  String get weakPassword;

  /// No description provided for @weightDiffNegative.
  ///
  /// In uk, this message translates to:
  /// **'{diff} кг'**
  String weightDiffNegative(String diff);

  /// No description provided for @weightDiffPositive.
  ///
  /// In uk, this message translates to:
  /// **'+{diff} кг'**
  String weightDiffPositive(String diff);

  /// No description provided for @weightHintExample.
  ///
  /// In uk, this message translates to:
  /// **'напр. 71.5'**
  String get weightHintExample;

  /// No description provided for @wrongPassword.
  ///
  /// In uk, this message translates to:
  /// **'Невірний пароль.'**
  String get wrongPassword;

  /// No description provided for @activityCycling.
  ///
  /// In uk, this message translates to:
  /// **'Вело'**
  String get activityCycling;

  /// No description provided for @activityKcalEstimate.
  ///
  /// In uk, this message translates to:
  /// **'~{kcal} ккал'**
  String activityKcalEstimate(String kcal);

  /// No description provided for @activityRunning.
  ///
  /// In uk, this message translates to:
  /// **'Біг'**
  String get activityRunning;

  /// No description provided for @activitySectionHint.
  ///
  /// In uk, this message translates to:
  /// **'Обери тип навантаження та збережи оцінку спалювання.'**
  String get activitySectionHint;

  /// No description provided for @activityStrength.
  ///
  /// In uk, this message translates to:
  /// **'Силові'**
  String get activityStrength;

  /// No description provided for @activitySwimming.
  ///
  /// In uk, this message translates to:
  /// **'Плавання'**
  String get activitySwimming;

  /// No description provided for @activityTitle.
  ///
  /// In uk, this message translates to:
  /// **'Активність'**
  String get activityTitle;

  /// No description provided for @activityWalking.
  ///
  /// In uk, this message translates to:
  /// **'Ходьба'**
  String get activityWalking;

  /// No description provided for @activityYoga.
  ///
  /// In uk, this message translates to:
  /// **'Йога'**
  String get activityYoga;

  /// No description provided for @add.
  ///
  /// In uk, this message translates to:
  /// **'Додати'**
  String get add;

  /// No description provided for @addIngredientsHint.
  ///
  /// In uk, this message translates to:
  /// **'Додайте інгредієнти'**
  String get addIngredientsHint;

  /// No description provided for @addMeasurementRecords.
  ///
  /// In uk, this message translates to:
  /// **'Додайте записи вимірювань'**
  String get addMeasurementRecords;

  /// No description provided for @addMoreDaysForTrend.
  ///
  /// In uk, this message translates to:
  /// **'Додай виміри в інший день щоб побачити динаміку'**
  String get addMoreDaysForTrend;

  /// No description provided for @addPhoto.
  ///
  /// In uk, this message translates to:
  /// **'Додати фото'**
  String get addPhoto;

  /// No description provided for @addToDiaryTitle.
  ///
  /// In uk, this message translates to:
  /// **'Додати в щоденник'**
  String get addToDiaryTitle;

  /// No description provided for @addToMeal.
  ///
  /// In uk, this message translates to:
  /// **'Додати до {meal}'**
  String addToMeal(String meal);

  /// No description provided for @addTooltip.
  ///
  /// In uk, this message translates to:
  /// **'Додати'**
  String get addTooltip;

  /// No description provided for @addWaterTitle.
  ///
  /// In uk, this message translates to:
  /// **'Додати воду'**
  String get addWaterTitle;

  /// No description provided for @addedToDiary.
  ///
  /// In uk, this message translates to:
  /// **'Додано в щоденник'**
  String get addedToDiary;

  /// No description provided for @badge7DayStreak.
  ///
  /// In uk, this message translates to:
  /// **'7 днів поспіль'**
  String get badge7DayStreak;

  /// No description provided for @badgeDone.
  ///
  /// In uk, this message translates to:
  /// **'Виконано'**
  String get badgeDone;

  /// No description provided for @badgeFirstEntry.
  ///
  /// In uk, this message translates to:
  /// **'Перший запис'**
  String get badgeFirstEntry;

  /// No description provided for @badgeFirstKilogram.
  ///
  /// In uk, this message translates to:
  /// **'Перший кілограм'**
  String get badgeFirstKilogram;

  /// No description provided for @badgeInProgress.
  ///
  /// In uk, this message translates to:
  /// **'В процесі'**
  String get badgeInProgress;

  /// No description provided for @badgeLocked.
  ///
  /// In uk, this message translates to:
  /// **'Заблоковано'**
  String get badgeLocked;

  /// No description provided for @badgeWaterBalance.
  ///
  /// In uk, this message translates to:
  /// **'Водний баланс'**
  String get badgeWaterBalance;

  /// No description provided for @badgesTab.
  ///
  /// In uk, this message translates to:
  /// **'Відзнаки'**
  String get badgesTab;

  /// No description provided for @barcodeProductNotFound.
  ///
  /// In uk, this message translates to:
  /// **'Продукт не знайдено. Спробуйте ввести вручну.'**
  String get barcodeProductNotFound;

  /// No description provided for @barcodeTooltip.
  ///
  /// In uk, this message translates to:
  /// **'Штрихкод'**
  String get barcodeTooltip;

  /// No description provided for @biceps.
  ///
  /// In uk, this message translates to:
  /// **'Біцепс'**
  String get biceps;

  /// No description provided for @bmi.
  ///
  /// In uk, this message translates to:
  /// **'ІМТ'**
  String get bmi;

  /// No description provided for @bmiDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Індекс маси тіла (ІМТ)'**
  String get bmiDialogTitle;

  /// No description provided for @bmiFormula.
  ///
  /// In uk, this message translates to:
  /// **'ІМТ = вага (кг) / зріст² (м)'**
  String get bmiFormula;

  /// No description provided for @bmiNormal.
  ///
  /// In uk, this message translates to:
  /// **'Норма'**
  String get bmiNormal;

  /// No description provided for @bmiObese.
  ///
  /// In uk, this message translates to:
  /// **'Ожиріння'**
  String get bmiObese;

  /// No description provided for @bmiOverweight.
  ///
  /// In uk, this message translates to:
  /// **'Надмірна вага'**
  String get bmiOverweight;

  /// No description provided for @bmiRangeRow.
  ///
  /// In uk, this message translates to:
  /// **'{range} — {label}'**
  String bmiRangeRow(String range, String label);

  /// No description provided for @bmiUnderweight.
  ///
  /// In uk, this message translates to:
  /// **'Недостатня вага'**
  String get bmiUnderweight;

  /// No description provided for @bodyMeasurements.
  ///
  /// In uk, this message translates to:
  /// **'Виміри тіла'**
  String get bodyMeasurements;

  /// No description provided for @calf.
  ///
  /// In uk, this message translates to:
  /// **'Гомілка'**
  String get calf;

  /// No description provided for @calories.
  ///
  /// In uk, this message translates to:
  /// **'Калорії'**
  String get calories;

  /// No description provided for @caloriesChart.
  ///
  /// In uk, this message translates to:
  /// **'Калорії'**
  String get caloriesChart;

  /// No description provided for @caloriesKcal.
  ///
  /// In uk, this message translates to:
  /// **'🔥 Калорії (ккал)'**
  String get caloriesKcal;

  /// No description provided for @carbs.
  ///
  /// In uk, this message translates to:
  /// **'Вуглеводи'**
  String get carbs;

  /// No description provided for @carbsG.
  ///
  /// In uk, this message translates to:
  /// **'🌾 Вуглеводи (г)'**
  String get carbsG;

  /// No description provided for @carbsShort.
  ///
  /// In uk, this message translates to:
  /// **'вугл.'**
  String get carbsShort;

  /// No description provided for @changeQuantity.
  ///
  /// In uk, this message translates to:
  /// **'Змінити кількість'**
  String get changeQuantity;

  /// No description provided for @chest.
  ///
  /// In uk, this message translates to:
  /// **'Груди'**
  String get chest;

  /// No description provided for @cholesterolMg.
  ///
  /// In uk, this message translates to:
  /// **'Холестерин (мг)'**
  String get cholesterolMg;

  /// No description provided for @close.
  ///
  /// In uk, this message translates to:
  /// **'Закрити'**
  String get close;

  /// No description provided for @consumptionLabel.
  ///
  /// In uk, this message translates to:
  /// **'Споживання'**
  String get consumptionLabel;

  /// No description provided for @cookingTab.
  ///
  /// In uk, this message translates to:
  /// **'Приготування'**
  String get cookingTab;

  /// No description provided for @createCustomDish.
  ///
  /// In uk, this message translates to:
  /// **'Створити власну страву'**
  String get createCustomDish;

  /// No description provided for @createDishTitle.
  ///
  /// In uk, this message translates to:
  /// **'Створити страву'**
  String get createDishTitle;

  /// No description provided for @dataUnavailable.
  ///
  /// In uk, this message translates to:
  /// **'Дані недоступні'**
  String get dataUnavailable;

  /// No description provided for @datePickerHelp.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть день'**
  String get datePickerHelp;

  /// No description provided for @defaultDishName.
  ///
  /// In uk, this message translates to:
  /// **'Страва'**
  String get defaultDishName;

  /// No description provided for @deleted.
  ///
  /// In uk, this message translates to:
  /// **'Видалено'**
  String get deleted;

  /// No description provided for @detailedNutrients.
  ///
  /// In uk, this message translates to:
  /// **'Детальні поживні речовини'**
  String get detailedNutrients;

  /// No description provided for @detailsTooltip.
  ///
  /// In uk, this message translates to:
  /// **'Деталі'**
  String get detailsTooltip;

  /// No description provided for @diaryToday.
  ///
  /// In uk, this message translates to:
  /// **'Щоденник сьогодні'**
  String get diaryToday;

  /// No description provided for @diaryTodaySelected.
  ///
  /// In uk, this message translates to:
  /// **'✓ Щоденник сьогодні'**
  String get diaryTodaySelected;

  /// No description provided for @dishNameHint.
  ///
  /// In uk, this message translates to:
  /// **'Назва страви'**
  String get dishNameHint;

  /// No description provided for @dishSaved.
  ///
  /// In uk, this message translates to:
  /// **'Страву збережено!'**
  String get dishSaved;

  /// No description provided for @emptyMeal.
  ///
  /// In uk, this message translates to:
  /// **'Поки порожньо'**
  String get emptyMeal;

  /// No description provided for @entrySubtitle.
  ///
  /// In uk, this message translates to:
  /// **'{name} • {calories} ккал'**
  String entrySubtitle(String name, String calories);

  /// No description provided for @entrySubtitleWithGrams.
  ///
  /// In uk, this message translates to:
  /// **'{name} — {grams}г • {calories} ккал'**
  String entrySubtitleWithGrams(String name, String grams, String calories);

  /// No description provided for @fat.
  ///
  /// In uk, this message translates to:
  /// **'Жири'**
  String get fat;

  /// No description provided for @fatG.
  ///
  /// In uk, this message translates to:
  /// **'🧈 Жири (г)'**
  String get fatG;

  /// No description provided for @fatsShort.
  ///
  /// In uk, this message translates to:
  /// **'жири'**
  String get fatsShort;

  /// No description provided for @favourites.
  ///
  /// In uk, this message translates to:
  /// **'Улюблені'**
  String get favourites;

  /// No description provided for @fiber.
  ///
  /// In uk, this message translates to:
  /// **'Волокна'**
  String get fiber;

  /// No description provided for @fiberG.
  ///
  /// In uk, this message translates to:
  /// **'Волокна (г)'**
  String get fiberG;

  /// No description provided for @foodAddedToMeal.
  ///
  /// In uk, this message translates to:
  /// **'{name} додано до {meal}'**
  String foodAddedToMeal(String name, String meal);

  /// No description provided for @foodAdditivesTab.
  ///
  /// In uk, this message translates to:
  /// **'ХАРЧОВІ ДОБАВКИ'**
  String get foodAdditivesTab;

  /// No description provided for @frequentSearches.
  ///
  /// In uk, this message translates to:
  /// **'Найчастіші запити'**
  String get frequentSearches;

  /// No description provided for @friendFallback.
  ///
  /// In uk, this message translates to:
  /// **'друже'**
  String get friendFallback;

  /// No description provided for @goal.
  ///
  /// In uk, this message translates to:
  /// **'Ціль'**
  String get goal;

  /// No description provided for @gotIt.
  ///
  /// In uk, this message translates to:
  /// **'Зрозуміло'**
  String get gotIt;

  /// No description provided for @gramsLabel.
  ///
  /// In uk, this message translates to:
  /// **'Грами'**
  String get gramsLabel;

  /// No description provided for @height.
  ///
  /// In uk, this message translates to:
  /// **'Зріст'**
  String get height;

  /// No description provided for @heightValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} см'**
  String heightValue(String value);

  /// No description provided for @hips.
  ///
  /// In uk, this message translates to:
  /// **'Стегна'**
  String get hips;

  /// No description provided for @howManyGrams.
  ///
  /// In uk, this message translates to:
  /// **'Скільки грам додати?'**
  String get howManyGrams;

  /// No description provided for @ingredientLine.
  ///
  /// In uk, this message translates to:
  /// **'{grams}г · {kcal} ккал'**
  String ingredientLine(String grams, String kcal);

  /// No description provided for @ingredients.
  ///
  /// In uk, this message translates to:
  /// **'Інгредієнти'**
  String get ingredients;

  /// No description provided for @ingredientsTab.
  ///
  /// In uk, this message translates to:
  /// **'Інгредієнти'**
  String get ingredientsTab;

  /// No description provided for @kcalPer100g.
  ///
  /// In uk, this message translates to:
  /// **'{kcal} ккал / 100 г'**
  String kcalPer100g(String kcal);

  /// No description provided for @kcalPerServing.
  ///
  /// In uk, this message translates to:
  /// **'{calories} ккал / порція'**
  String kcalPerServing(String calories);

  /// No description provided for @kcalRing.
  ///
  /// In uk, this message translates to:
  /// **'{consumed} / {limit} ккал'**
  String kcalRing(String consumed, String limit);

  /// No description provided for @kcalShort.
  ///
  /// In uk, this message translates to:
  /// **'ккал'**
  String get kcalShort;

  /// No description provided for @kcalValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} ккал'**
  String kcalValue(String value);

  /// No description provided for @logParameters.
  ///
  /// In uk, this message translates to:
  /// **'Запис параметрів'**
  String get logParameters;

  /// No description provided for @logViaApri.
  ///
  /// In uk, this message translates to:
  /// **'Записати через Apri'**
  String get logViaApri;

  /// No description provided for @logViaApriSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Фото та оцінка нейромережею'**
  String get logViaApriSubtitle;

  /// No description provided for @logWeight.
  ///
  /// In uk, this message translates to:
  /// **'Записати вагу'**
  String get logWeight;

  /// No description provided for @logWeightManual.
  ///
  /// In uk, this message translates to:
  /// **'Ввести вагу вручну'**
  String get logWeightManual;

  /// No description provided for @macroCarbsInfo.
  ///
  /// In uk, this message translates to:
  /// **'Рекомендована ціль береться з вашого профілю (users/targetCarbsG).'**
  String get macroCarbsInfo;

  /// No description provided for @macroCarbsShort.
  ///
  /// In uk, this message translates to:
  /// **'ВУГЛ'**
  String get macroCarbsShort;

  /// No description provided for @macroCarbsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Вуглеводи'**
  String get macroCarbsTitle;

  /// No description provided for @macroFatInfo.
  ///
  /// In uk, this message translates to:
  /// **'Рекомендована ціль береться з вашого профілю (users/targetFatG).'**
  String get macroFatInfo;

  /// No description provided for @macroFatShort.
  ///
  /// In uk, this message translates to:
  /// **'ЖИР'**
  String get macroFatShort;

  /// No description provided for @macroFatTitle.
  ///
  /// In uk, this message translates to:
  /// **'Жири'**
  String get macroFatTitle;

  /// No description provided for @macroProteinInfo.
  ///
  /// In uk, this message translates to:
  /// **'Рекомендована ціль береться з вашого профілю (users/targetProteinG).'**
  String get macroProteinInfo;

  /// No description provided for @macroProteinShort.
  ///
  /// In uk, this message translates to:
  /// **'БІЛ'**
  String get macroProteinShort;

  /// No description provided for @macroProteinTitle.
  ///
  /// In uk, this message translates to:
  /// **'Білки'**
  String get macroProteinTitle;

  /// No description provided for @macroRow.
  ///
  /// In uk, this message translates to:
  /// **'{label}: {current}/{goal}г'**
  String macroRow(String label, String current, String goal);

  /// No description provided for @macroValue.
  ///
  /// In uk, this message translates to:
  /// **'{label}: {value} г'**
  String macroValue(String label, String value);

  /// No description provided for @mainNutrients.
  ///
  /// In uk, this message translates to:
  /// **'Основні поживні речовини'**
  String get mainNutrients;

  /// No description provided for @manualEntry.
  ///
  /// In uk, this message translates to:
  /// **'Записати значення'**
  String get manualEntry;

  /// No description provided for @manualEntryTitle.
  ///
  /// In uk, this message translates to:
  /// **'Записати значення'**
  String get manualEntryTitle;

  /// No description provided for @mealBreakfast.
  ///
  /// In uk, this message translates to:
  /// **'Сніданок'**
  String get mealBreakfast;

  /// No description provided for @mealDinner.
  ///
  /// In uk, this message translates to:
  /// **'Вечеря'**
  String get mealDinner;

  /// No description provided for @mealLunch.
  ///
  /// In uk, this message translates to:
  /// **'Обід'**
  String get mealLunch;

  /// No description provided for @mealSnack.
  ///
  /// In uk, this message translates to:
  /// **'Перекус'**
  String get mealSnack;

  /// No description provided for @mealSnack2.
  ///
  /// In uk, this message translates to:
  /// **'Другий перекус'**
  String get mealSnack2;

  /// No description provided for @mealSnack3.
  ///
  /// In uk, this message translates to:
  /// **'Третій перекус'**
  String get mealSnack3;

  /// No description provided for @mealTypeLabel.
  ///
  /// In uk, this message translates to:
  /// **'Прийом їжі'**
  String get mealTypeLabel;

  /// No description provided for @mealsSectionTitle.
  ///
  /// In uk, this message translates to:
  /// **'Прийоми їжі'**
  String get mealsSectionTitle;

  /// No description provided for @measurementsSection.
  ///
  /// In uk, this message translates to:
  /// **'Вимірювання'**
  String get measurementsSection;

  /// No description provided for @myDishes.
  ///
  /// In uk, this message translates to:
  /// **'Мої страви'**
  String get myDishes;

  /// No description provided for @myDishesSelected.
  ///
  /// In uk, this message translates to:
  /// **'✓ Мої страви'**
  String get myDishesSelected;

  /// No description provided for @myMetrics.
  ///
  /// In uk, this message translates to:
  /// **'Мої показники'**
  String get myMetrics;

  /// No description provided for @myProgress.
  ///
  /// In uk, this message translates to:
  /// **'Мій прогрес'**
  String get myProgress;

  /// No description provided for @neck.
  ///
  /// In uk, this message translates to:
  /// **'Шия'**
  String get neck;

  /// No description provided for @newGramsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Нові грами'**
  String get newGramsTitle;

  /// No description provided for @noCaloriesPer100g.
  ///
  /// In uk, this message translates to:
  /// **'Немає даних про калорії на 100 г'**
  String get noCaloriesPer100g;

  /// No description provided for @noSavedDishes.
  ///
  /// In uk, this message translates to:
  /// **'У журналі ще немає збережених страв.'**
  String get noSavedDishes;

  /// No description provided for @notEnoughChartData.
  ///
  /// In uk, this message translates to:
  /// **'Недостатньо даних для графіка'**
  String get notEnoughChartData;

  /// No description provided for @notEnoughData.
  ///
  /// In uk, this message translates to:
  /// **'Недостатньо даних'**
  String get notEnoughData;

  /// No description provided for @nothingFound.
  ///
  /// In uk, this message translates to:
  /// **'Нічого не знайдено'**
  String get nothingFound;

  /// No description provided for @nutritionPer100g.
  ///
  /// In uk, this message translates to:
  /// **'Харчова цінність (на 100г)'**
  String get nutritionPer100g;

  /// No description provided for @nutritionalValueTab.
  ///
  /// In uk, this message translates to:
  /// **'ХАРЧОВА ЦІННІСТЬ'**
  String get nutritionalValueTab;

  /// No description provided for @parametersUpdated.
  ///
  /// In uk, this message translates to:
  /// **'Параметри успішно оновлено!'**
  String get parametersUpdated;

  /// No description provided for @period30d.
  ///
  /// In uk, this message translates to:
  /// **'30д'**
  String get period30d;

  /// No description provided for @period7d.
  ///
  /// In uk, this message translates to:
  /// **'7д'**
  String get period7d;

  /// No description provided for @period90d.
  ///
  /// In uk, this message translates to:
  /// **'90д'**
  String get period90d;

  /// No description provided for @periodAll.
  ///
  /// In uk, this message translates to:
  /// **'Все'**
  String get periodAll;

  /// No description provided for @potassiumMg.
  ///
  /// In uk, this message translates to:
  /// **'Калій (мг)'**
  String get potassiumMg;

  /// No description provided for @productOrDishNameHint.
  ///
  /// In uk, this message translates to:
  /// **'Назва продукту або страви'**
  String get productOrDishNameHint;

  /// No description provided for @productsMinChars.
  ///
  /// In uk, this message translates to:
  /// **'Введіть щонайменше 2 символи в полі пошуку, щоб знайти продукти в Open Food Facts.'**
  String get productsMinChars;

  /// No description provided for @protein.
  ///
  /// In uk, this message translates to:
  /// **'Білки'**
  String get protein;

  /// No description provided for @proteinG.
  ///
  /// In uk, this message translates to:
  /// **'🥩 Білки (г)'**
  String get proteinG;

  /// No description provided for @proteinsShort.
  ///
  /// In uk, this message translates to:
  /// **'білки'**
  String get proteinsShort;

  /// No description provided for @quantity.
  ///
  /// In uk, this message translates to:
  /// **'Кількість'**
  String get quantity;

  /// No description provided for @quantityUpdated.
  ///
  /// In uk, this message translates to:
  /// **'Кількість оновлено'**
  String get quantityUpdated;

  /// No description provided for @quickAdd.
  ///
  /// In uk, this message translates to:
  /// **'Додати'**
  String get quickAdd;

  /// No description provided for @quickApri.
  ///
  /// In uk, this message translates to:
  /// **'Apri'**
  String get quickApri;

  /// No description provided for @quickBarcode.
  ///
  /// In uk, this message translates to:
  /// **'Штрихкод'**
  String get quickBarcode;

  /// No description provided for @quickPhoto.
  ///
  /// In uk, this message translates to:
  /// **'Фото'**
  String get quickPhoto;

  /// No description provided for @recentSearches.
  ///
  /// In uk, this message translates to:
  /// **'Недавні пошуки'**
  String get recentSearches;

  /// No description provided for @recipeMacrosLine.
  ///
  /// In uk, this message translates to:
  /// **'{calories} ккал на порцію · Б {protein} г · Ж {fat} г · В {carbs} г'**
  String recipeMacrosLine(
    String calories,
    String protein,
    String fat,
    String carbs,
  );

  /// No description provided for @recipeNotFound.
  ///
  /// In uk, this message translates to:
  /// **'Рецепт не знайдено'**
  String get recipeNotFound;

  /// No description provided for @recipeTitle.
  ///
  /// In uk, this message translates to:
  /// **'Рецепт'**
  String get recipeTitle;

  /// No description provided for @retry.
  ///
  /// In uk, this message translates to:
  /// **'Повторити'**
  String get retry;

  /// No description provided for @returnToToday.
  ///
  /// In uk, this message translates to:
  /// **'Повернутись до сьогодні'**
  String get returnToToday;

  /// No description provided for @saturatedFatG.
  ///
  /// In uk, this message translates to:
  /// **'Насичені жири (г)'**
  String get saturatedFatG;

  /// No description provided for @saveDish.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти страву'**
  String get saveDish;

  /// No description provided for @saveMeasurements.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти виміри'**
  String get saveMeasurements;

  /// No description provided for @saveMeasurementsFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти виміри. Спробуйте ще раз.'**
  String get saveMeasurementsFailed;

  /// No description provided for @saveTo.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти в'**
  String get saveTo;

  /// No description provided for @saveWorkout.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти тренування'**
  String get saveWorkout;

  /// No description provided for @saved.
  ///
  /// In uk, this message translates to:
  /// **'Збережено'**
  String get saved;

  /// No description provided for @savedExclamation.
  ///
  /// In uk, this message translates to:
  /// **'Збережено!'**
  String get savedExclamation;

  /// No description provided for @searchEmptyHint.
  ///
  /// In uk, this message translates to:
  /// **'Почніть з пошуку або оберіть продукт на інших вкладках.'**
  String get searchEmptyHint;

  /// No description provided for @searchHint.
  ///
  /// In uk, this message translates to:
  /// **'Шукати продукти, страви, рецепти...'**
  String get searchHint;

  /// No description provided for @selectActivity.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть активність'**
  String get selectActivity;

  /// No description provided for @serving100g.
  ///
  /// In uk, this message translates to:
  /// **'100 г'**
  String get serving100g;

  /// No description provided for @serving100ml.
  ///
  /// In uk, this message translates to:
  /// **'100 мл'**
  String get serving100ml;

  /// No description provided for @serving10g.
  ///
  /// In uk, this message translates to:
  /// **'10 г'**
  String get serving10g;

  /// No description provided for @serving150g.
  ///
  /// In uk, this message translates to:
  /// **'150 г'**
  String get serving150g;

  /// No description provided for @serving200g.
  ///
  /// In uk, this message translates to:
  /// **'200 г'**
  String get serving200g;

  /// No description provided for @serving250g.
  ///
  /// In uk, this message translates to:
  /// **'250 г'**
  String get serving250g;

  /// No description provided for @serving250ml.
  ///
  /// In uk, this message translates to:
  /// **'250 мл'**
  String get serving250ml;

  /// No description provided for @serving50g.
  ///
  /// In uk, this message translates to:
  /// **'50 г'**
  String get serving50g;

  /// No description provided for @serving50ml.
  ///
  /// In uk, this message translates to:
  /// **'50 мл'**
  String get serving50ml;

  /// No description provided for @serving5g.
  ///
  /// In uk, this message translates to:
  /// **'5 г'**
  String get serving5g;

  /// No description provided for @servingEggLarge70.
  ///
  /// In uk, this message translates to:
  /// **'велике (70 г)'**
  String get servingEggLarge70;

  /// No description provided for @servingEggPiece55.
  ///
  /// In uk, this message translates to:
  /// **'штука (55 г)'**
  String get servingEggPiece55;

  /// No description provided for @servingGlass200.
  ///
  /// In uk, this message translates to:
  /// **'склянка (200 мл)'**
  String get servingGlass200;

  /// No description provided for @servingHandful30.
  ///
  /// In uk, this message translates to:
  /// **'жменя (30 г)'**
  String get servingHandful30;

  /// No description provided for @servingPiece150.
  ///
  /// In uk, this message translates to:
  /// **'штука (150 г)'**
  String get servingPiece150;

  /// No description provided for @servingPortion100.
  ///
  /// In uk, this message translates to:
  /// **'порція (100 г)'**
  String get servingPortion100;

  /// No description provided for @servingPortion150.
  ///
  /// In uk, this message translates to:
  /// **'порція (150 г)'**
  String get servingPortion150;

  /// No description provided for @servingPortion200.
  ///
  /// In uk, this message translates to:
  /// **'порція (200 г)'**
  String get servingPortion200;

  /// No description provided for @servingPortion50.
  ///
  /// In uk, this message translates to:
  /// **'порція (50 г)'**
  String get servingPortion50;

  /// No description provided for @servingRecipePortion.
  ///
  /// In uk, this message translates to:
  /// **'порція рецепту'**
  String get servingRecipePortion;

  /// No description provided for @servingSlice20.
  ///
  /// In uk, this message translates to:
  /// **'скибочка (20 г)'**
  String get servingSlice20;

  /// No description provided for @servingSlice30.
  ///
  /// In uk, this message translates to:
  /// **'скибочка (30 г)'**
  String get servingSlice30;

  /// No description provided for @servingSlice50.
  ///
  /// In uk, this message translates to:
  /// **'скибочка (50 г)'**
  String get servingSlice50;

  /// No description provided for @servingUnitG.
  ///
  /// In uk, this message translates to:
  /// **'г'**
  String get servingUnitG;

  /// No description provided for @servingUnitMl.
  ///
  /// In uk, this message translates to:
  /// **'мл'**
  String get servingUnitMl;

  /// No description provided for @servingsCount.
  ///
  /// In uk, this message translates to:
  /// **'Кількість порцій:'**
  String get servingsCount;

  /// No description provided for @servingsShort.
  ///
  /// In uk, this message translates to:
  /// **'порц.'**
  String get servingsShort;

  /// No description provided for @sodiumMg.
  ///
  /// In uk, this message translates to:
  /// **'Натрій (мг)'**
  String get sodiumMg;

  /// No description provided for @statisticsTab.
  ///
  /// In uk, this message translates to:
  /// **'Статистика'**
  String get statisticsTab;

  /// No description provided for @sugarG.
  ///
  /// In uk, this message translates to:
  /// **'Цукор (г)'**
  String get sugarG;

  /// No description provided for @tabAll.
  ///
  /// In uk, this message translates to:
  /// **'Все'**
  String get tabAll;

  /// No description provided for @tabDishes.
  ///
  /// In uk, this message translates to:
  /// **'Страви'**
  String get tabDishes;

  /// No description provided for @tabProducts.
  ///
  /// In uk, this message translates to:
  /// **'Продукти'**
  String get tabProducts;

  /// No description provided for @tabRecipes.
  ///
  /// In uk, this message translates to:
  /// **'Рецепти'**
  String get tabRecipes;

  /// No description provided for @tapToUpdate.
  ///
  /// In uk, this message translates to:
  /// **'Натисни щоб оновити'**
  String get tapToUpdate;

  /// No description provided for @todayShort.
  ///
  /// In uk, this message translates to:
  /// **'Сьог'**
  String get todayShort;

  /// No description provided for @totalDishWeight.
  ///
  /// In uk, this message translates to:
  /// **'г — загальна вага страви'**
  String get totalDishWeight;

  /// No description provided for @unitG.
  ///
  /// In uk, this message translates to:
  /// **'г'**
  String get unitG;

  /// No description provided for @unitGram.
  ///
  /// In uk, this message translates to:
  /// **'г'**
  String get unitGram;

  /// No description provided for @unitL.
  ///
  /// In uk, this message translates to:
  /// **'л'**
  String get unitL;

  /// No description provided for @unitLabel.
  ///
  /// In uk, this message translates to:
  /// **'Одиниця'**
  String get unitLabel;

  /// No description provided for @unitMl.
  ///
  /// In uk, this message translates to:
  /// **'мл'**
  String get unitMl;

  /// No description provided for @unitPiece.
  ///
  /// In uk, this message translates to:
  /// **'штука'**
  String get unitPiece;

  /// No description provided for @unitServing.
  ///
  /// In uk, this message translates to:
  /// **'порція'**
  String get unitServing;

  /// No description provided for @userNotAuthorized.
  ///
  /// In uk, this message translates to:
  /// **'Користувач не авторизований'**
  String get userNotAuthorized;

  /// No description provided for @waist.
  ///
  /// In uk, this message translates to:
  /// **'Талія'**
  String get waist;

  /// No description provided for @waterAdd250.
  ///
  /// In uk, this message translates to:
  /// **'+250 мл'**
  String get waterAdd250;

  /// No description provided for @waterAdd500.
  ///
  /// In uk, this message translates to:
  /// **'+500 мл'**
  String get waterAdd500;

  /// No description provided for @waterChart.
  ///
  /// In uk, this message translates to:
  /// **'Вода'**
  String get waterChart;

  /// No description provided for @waterProgress.
  ///
  /// In uk, this message translates to:
  /// **'{percent}% цілі · {ml} мл'**
  String waterProgress(String percent, String ml);

  /// No description provided for @waterTitle.
  ///
  /// In uk, this message translates to:
  /// **'Вода'**
  String get waterTitle;

  /// No description provided for @weekdayFri.
  ///
  /// In uk, this message translates to:
  /// **'Пт'**
  String get weekdayFri;

  /// No description provided for @weekdayMon.
  ///
  /// In uk, this message translates to:
  /// **'Пн'**
  String get weekdayMon;

  /// No description provided for @weekdaySat.
  ///
  /// In uk, this message translates to:
  /// **'Сб'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In uk, this message translates to:
  /// **'Нд'**
  String get weekdaySun;

  /// No description provided for @weekdayThu.
  ///
  /// In uk, this message translates to:
  /// **'Чт'**
  String get weekdayThu;

  /// No description provided for @weekdayTue.
  ///
  /// In uk, this message translates to:
  /// **'Вт'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In uk, this message translates to:
  /// **'Ср'**
  String get weekdayWed;

  /// No description provided for @weight.
  ///
  /// In uk, this message translates to:
  /// **'Вага'**
  String get weight;

  /// No description provided for @weightExample.
  ///
  /// In uk, this message translates to:
  /// **'Наприклад 72.5'**
  String get weightExample;

  /// No description provided for @weightKgTitle.
  ///
  /// In uk, this message translates to:
  /// **'Вага, кг'**
  String get weightKgTitle;

  /// No description provided for @weightValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} кг'**
  String weightValue(String value);

  /// No description provided for @yourBmi.
  ///
  /// In uk, this message translates to:
  /// **'Ваш ІМТ: {value} — {label}'**
  String yourBmi(String value, String label);

  /// No description provided for @barcodeScannerHint.
  ///
  /// In uk, this message translates to:
  /// **'Наведи камеру на штрихкод'**
  String get barcodeScannerHint;

  /// No description provided for @barcodeScannerTitle.
  ///
  /// In uk, this message translates to:
  /// **'Сканування штрихкоду'**
  String get barcodeScannerTitle;

  /// No description provided for @createGoalDeadline.
  ///
  /// In uk, this message translates to:
  /// **'Дедлайн'**
  String get createGoalDeadline;

  /// No description provided for @createGoalDescriptionLabel.
  ///
  /// In uk, this message translates to:
  /// **'Опис'**
  String get createGoalDescriptionLabel;

  /// No description provided for @createGoalNameLabel.
  ///
  /// In uk, this message translates to:
  /// **'Назва'**
  String get createGoalNameLabel;

  /// No description provided for @createGoalSubmit.
  ///
  /// In uk, this message translates to:
  /// **'Створити ціль'**
  String get createGoalSubmit;

  /// No description provided for @createGoalTargetLabel.
  ///
  /// In uk, this message translates to:
  /// **'Цільове значення'**
  String get createGoalTargetLabel;

  /// No description provided for @createGoalTitle.
  ///
  /// In uk, this message translates to:
  /// **'Нова ціль'**
  String get createGoalTitle;

  /// No description provided for @createGoalTypeCalories.
  ///
  /// In uk, this message translates to:
  /// **'Ккал'**
  String get createGoalTypeCalories;

  /// No description provided for @createGoalTypeCustom.
  ///
  /// In uk, this message translates to:
  /// **'Своя'**
  String get createGoalTypeCustom;

  /// No description provided for @createGoalTypeWater.
  ///
  /// In uk, this message translates to:
  /// **'Вода'**
  String get createGoalTypeWater;

  /// No description provided for @createGoalTypeWeight.
  ///
  /// In uk, this message translates to:
  /// **'Вага'**
  String get createGoalTypeWeight;

  /// No description provided for @createGoalTypeWorkout.
  ///
  /// In uk, this message translates to:
  /// **'Трен'**
  String get createGoalTypeWorkout;

  /// No description provided for @createGoalUnitCustom.
  ///
  /// In uk, this message translates to:
  /// **'од.'**
  String get createGoalUnitCustom;

  /// No description provided for @createGoalUnitGlasses.
  ///
  /// In uk, this message translates to:
  /// **'склянок'**
  String get createGoalUnitGlasses;

  /// No description provided for @createGoalUnitKcal.
  ///
  /// In uk, this message translates to:
  /// **'ккал'**
  String get createGoalUnitKcal;

  /// No description provided for @createGoalUnitKg.
  ///
  /// In uk, this message translates to:
  /// **'кг'**
  String get createGoalUnitKg;

  /// No description provided for @createGoalUnitLabel.
  ///
  /// In uk, this message translates to:
  /// **'Одиниці'**
  String get createGoalUnitLabel;

  /// No description provided for @createGoalUnitTimes.
  ///
  /// In uk, this message translates to:
  /// **'разів'**
  String get createGoalUnitTimes;

  /// No description provided for @createGoalValidation.
  ///
  /// In uk, this message translates to:
  /// **'Заповніть назву та ціль'**
  String get createGoalValidation;

  /// No description provided for @foodDetailAdd.
  ///
  /// In uk, this message translates to:
  /// **'Додати'**
  String get foodDetailAdd;

  /// No description provided for @foodDetailAddIngredient.
  ///
  /// In uk, this message translates to:
  /// **'Додати інгредієнт'**
  String get foodDetailAddIngredient;

  /// No description provided for @foodDetailAddIngredientRequired.
  ///
  /// In uk, this message translates to:
  /// **'Додай хоча б один інгредієнт.'**
  String get foodDetailAddIngredientRequired;

  /// No description provided for @foodDetailAddToJournal.
  ///
  /// In uk, this message translates to:
  /// **'✓ Додати до щоденника'**
  String get foodDetailAddToJournal;

  /// No description provided for @foodDetailAddedToJournal.
  ///
  /// In uk, this message translates to:
  /// **'Додано до щоденника'**
  String get foodDetailAddedToJournal;

  /// No description provided for @foodDetailAmountLabel.
  ///
  /// In uk, this message translates to:
  /// **'Кількість'**
  String get foodDetailAmountLabel;

  /// No description provided for @foodDetailCancel.
  ///
  /// In uk, this message translates to:
  /// **'Скасувати'**
  String get foodDetailCancel;

  /// No description provided for @foodDetailCarbs.
  ///
  /// In uk, this message translates to:
  /// **'🌾 Вуглеводи'**
  String get foodDetailCarbs;

  /// No description provided for @foodDetailCheckIngredients.
  ///
  /// In uk, this message translates to:
  /// **'Перевір назви та грами інгредієнтів.'**
  String get foodDetailCheckIngredients;

  /// No description provided for @foodDetailChooseMeal.
  ///
  /// In uk, this message translates to:
  /// **'Обери прийом їжі'**
  String get foodDetailChooseMeal;

  /// No description provided for @foodDetailDateTimeFormat.
  ///
  /// In uk, this message translates to:
  /// **'{day} {month} {year} · {time}'**
  String foodDetailDateTimeFormat(
    String day,
    String month,
    String year,
    String time,
  );

  /// No description provided for @foodDetailEdit.
  ///
  /// In uk, this message translates to:
  /// **'Редагувати'**
  String get foodDetailEdit;

  /// No description provided for @foodDetailEnergyTitle.
  ///
  /// In uk, this message translates to:
  /// **'Енергія'**
  String get foodDetailEnergyTitle;

  /// No description provided for @foodDetailFat.
  ///
  /// In uk, this message translates to:
  /// **'🧈 Жири'**
  String get foodDetailFat;

  /// No description provided for @foodDetailFavouriteUpdateFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося оновити обране'**
  String get foodDetailFavouriteUpdateFailed;

  /// No description provided for @foodDetailGramsDialogTitle.
  ///
  /// In uk, this message translates to:
  /// **'Грами: {name}'**
  String foodDetailGramsDialogTitle(String name);

  /// No description provided for @foodDetailGramsLabel.
  ///
  /// In uk, this message translates to:
  /// **'Грами'**
  String get foodDetailGramsLabel;

  /// No description provided for @foodDetailGramsSuffix.
  ///
  /// In uk, this message translates to:
  /// **'г'**
  String get foodDetailGramsSuffix;

  /// No description provided for @foodDetailIngredientGrams.
  ///
  /// In uk, this message translates to:
  /// **'{grams} г'**
  String foodDetailIngredientGrams(String grams);

  /// No description provided for @foodDetailIngredientsSaved.
  ///
  /// In uk, this message translates to:
  /// **'Інгредієнти збережено!'**
  String get foodDetailIngredientsSaved;

  /// No description provided for @foodDetailIngredientsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Інгредієнти'**
  String get foodDetailIngredientsTitle;

  /// No description provided for @foodDetailKcalGoal.
  ///
  /// In uk, this message translates to:
  /// **'/ {goal} ккал'**
  String foodDetailKcalGoal(String goal);

  /// No description provided for @foodDetailKcalValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} ккал'**
  String foodDetailKcalValue(String value);

  /// No description provided for @foodDetailMealBreakfast.
  ///
  /// In uk, this message translates to:
  /// **'Сніданок'**
  String get foodDetailMealBreakfast;

  /// No description provided for @foodDetailMealChosenAfterAdd.
  ///
  /// In uk, this message translates to:
  /// **'Прийом їжі обирається після натискання «Додати до щоденника».'**
  String get foodDetailMealChosenAfterAdd;

  /// No description provided for @foodDetailMealDinner.
  ///
  /// In uk, this message translates to:
  /// **'Вечеря'**
  String get foodDetailMealDinner;

  /// No description provided for @foodDetailMealLunch.
  ///
  /// In uk, this message translates to:
  /// **'Обід'**
  String get foodDetailMealLunch;

  /// No description provided for @foodDetailMealSnack.
  ///
  /// In uk, this message translates to:
  /// **'Перекус'**
  String get foodDetailMealSnack;

  /// No description provided for @foodDetailNoIngredientsYet.
  ///
  /// In uk, this message translates to:
  /// **'Поки немає інгредієнтів. Натисни «Редагувати», щоб додати.'**
  String get foodDetailNoIngredientsYet;

  /// No description provided for @foodDetailNoMacroData.
  ///
  /// In uk, this message translates to:
  /// **'Немає даних БЖВ для діаграми'**
  String get foodDetailNoMacroData;

  /// No description provided for @foodDetailNutrientsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Поживні речовини'**
  String get foodDetailNutrientsTitle;

  /// No description provided for @foodDetailProtein.
  ///
  /// In uk, this message translates to:
  /// **'🥩 Білки'**
  String get foodDetailProtein;

  /// No description provided for @foodDetailSave.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get foodDetailSave;

  /// No description provided for @foodDetailSourceApriCreated.
  ///
  /// In uk, this message translates to:
  /// **'Створено в Apri'**
  String get foodDetailSourceApriCreated;

  /// No description provided for @foodDetailSourceCustom.
  ///
  /// In uk, this message translates to:
  /// **'Моя страва'**
  String get foodDetailSourceCustom;

  /// No description provided for @foodDetailSourceLocal.
  ///
  /// In uk, this message translates to:
  /// **'Локальна база'**
  String get foodDetailSourceLocal;

  /// No description provided for @foodDetailSourceManual.
  ///
  /// In uk, this message translates to:
  /// **'Вручну'**
  String get foodDetailSourceManual;

  /// No description provided for @foodDetailSourceRecipe.
  ///
  /// In uk, this message translates to:
  /// **'Рецепт ApriGoal'**
  String get foodDetailSourceRecipe;

  /// No description provided for @geminiErrorGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Щось пішло не так. Спробуй ще раз.'**
  String get geminiErrorGeneric;

  /// No description provided for @geminiErrorNoNetwork.
  ///
  /// In uk, this message translates to:
  /// **'Немає підключення до інтернету.'**
  String get geminiErrorNoNetwork;

  /// No description provided for @geminiErrorRateLimit.
  ///
  /// In uk, this message translates to:
  /// **'Забагато запитів. Зачекай хвилину і спробуй ще раз.'**
  String get geminiErrorRateLimit;

  /// No description provided for @goalsDelete.
  ///
  /// In uk, this message translates to:
  /// **'Видалити'**
  String get goalsDelete;

  /// No description provided for @goalsEmptyActive.
  ///
  /// In uk, this message translates to:
  /// **'Додайте першу ціль (+)'**
  String get goalsEmptyActive;

  /// No description provided for @goalsEmptyCompleted.
  ///
  /// In uk, this message translates to:
  /// **'Немає виконаних'**
  String get goalsEmptyCompleted;

  /// No description provided for @goalsErrorPrefix.
  ///
  /// In uk, this message translates to:
  /// **'Помилка: {error}'**
  String goalsErrorPrefix(String error);

  /// No description provided for @goalsMarkDone.
  ///
  /// In uk, this message translates to:
  /// **'Виконано'**
  String get goalsMarkDone;

  /// No description provided for @goalsProgress.
  ///
  /// In uk, this message translates to:
  /// **'{current} / {target} {unit}'**
  String goalsProgress(String current, String target, String unit);

  /// No description provided for @goalsScreenTitle.
  ///
  /// In uk, this message translates to:
  /// **'SMART-цілі'**
  String get goalsScreenTitle;

  /// No description provided for @goalsTabActive.
  ///
  /// In uk, this message translates to:
  /// **'Активні'**
  String get goalsTabActive;

  /// No description provided for @goalsTabCompleted.
  ///
  /// In uk, this message translates to:
  /// **'Виконані'**
  String get goalsTabCompleted;

  /// No description provided for @monthApril.
  ///
  /// In uk, this message translates to:
  /// **'квітня'**
  String get monthApril;

  /// No description provided for @monthAugust.
  ///
  /// In uk, this message translates to:
  /// **'серпня'**
  String get monthAugust;

  /// No description provided for @monthDecember.
  ///
  /// In uk, this message translates to:
  /// **'грудня'**
  String get monthDecember;

  /// No description provided for @monthFebruary.
  ///
  /// In uk, this message translates to:
  /// **'лютого'**
  String get monthFebruary;

  /// No description provided for @monthJanuary.
  ///
  /// In uk, this message translates to:
  /// **'січня'**
  String get monthJanuary;

  /// No description provided for @monthJuly.
  ///
  /// In uk, this message translates to:
  /// **'липня'**
  String get monthJuly;

  /// No description provided for @monthJune.
  ///
  /// In uk, this message translates to:
  /// **'червня'**
  String get monthJune;

  /// No description provided for @monthMarch.
  ///
  /// In uk, this message translates to:
  /// **'березня'**
  String get monthMarch;

  /// No description provided for @monthMay.
  ///
  /// In uk, this message translates to:
  /// **'травня'**
  String get monthMay;

  /// No description provided for @monthNovember.
  ///
  /// In uk, this message translates to:
  /// **'листопада'**
  String get monthNovember;

  /// No description provided for @monthOctober.
  ///
  /// In uk, this message translates to:
  /// **'жовтня'**
  String get monthOctober;

  /// No description provided for @monthSeptember.
  ///
  /// In uk, this message translates to:
  /// **'вересня'**
  String get monthSeptember;

  /// No description provided for @notificationChannelWater.
  ///
  /// In uk, this message translates to:
  /// **'Вода'**
  String get notificationChannelWater;

  /// No description provided for @notificationChannelWaterDesc.
  ///
  /// In uk, this message translates to:
  /// **'Нагадування пити воду'**
  String get notificationChannelWaterDesc;

  /// No description provided for @notificationChannelWeight.
  ///
  /// In uk, this message translates to:
  /// **'Вага'**
  String get notificationChannelWeight;

  /// No description provided for @notificationChannelWeightDesc.
  ///
  /// In uk, this message translates to:
  /// **'Щотижневе зважування'**
  String get notificationChannelWeightDesc;

  /// No description provided for @notificationChannelWorkout.
  ///
  /// In uk, this message translates to:
  /// **'Тренування'**
  String get notificationChannelWorkout;

  /// No description provided for @notificationChannelWorkoutDesc.
  ///
  /// In uk, this message translates to:
  /// **'Нагадування про тренування'**
  String get notificationChannelWorkoutDesc;

  /// No description provided for @notificationTestBody.
  ///
  /// In uk, this message translates to:
  /// **'Якщо бачиш це — локальні сповіщення працюють! 🎉'**
  String get notificationTestBody;

  /// No description provided for @notificationTestTitle.
  ///
  /// In uk, this message translates to:
  /// **'Тест Aprigoal'**
  String get notificationTestTitle;

  /// No description provided for @notificationWaterBody.
  ///
  /// In uk, this message translates to:
  /// **'Не забудь попити води 💧'**
  String get notificationWaterBody;

  /// No description provided for @notificationWaterTitle.
  ///
  /// In uk, this message translates to:
  /// **'Час води'**
  String get notificationWaterTitle;

  /// No description provided for @notificationWeightBody.
  ///
  /// In uk, this message translates to:
  /// **'Час зважитись ⚖️'**
  String get notificationWeightBody;

  /// No description provided for @notificationWeightTitle.
  ///
  /// In uk, this message translates to:
  /// **'Вага'**
  String get notificationWeightTitle;

  /// No description provided for @notificationWorkoutBody.
  ///
  /// In uk, this message translates to:
  /// **'Час розім\'ятись 🏋️'**
  String get notificationWorkoutBody;

  /// No description provided for @notificationWorkoutTitle.
  ///
  /// In uk, this message translates to:
  /// **'Тренування'**
  String get notificationWorkoutTitle;

  /// No description provided for @notificationsDailyAt.
  ///
  /// In uk, this message translates to:
  /// **'Щодня {time}'**
  String notificationsDailyAt(String time);

  /// No description provided for @notificationsTestButton.
  ///
  /// In uk, this message translates to:
  /// **'Тест сповіщення'**
  String get notificationsTestButton;

  /// No description provided for @notificationsTestSent.
  ///
  /// In uk, this message translates to:
  /// **'Надіслано!'**
  String get notificationsTestSent;

  /// No description provided for @notificationsWaterReminder.
  ///
  /// In uk, this message translates to:
  /// **'Нагадування про воду'**
  String get notificationsWaterReminder;

  /// No description provided for @notificationsWaterTime.
  ///
  /// In uk, this message translates to:
  /// **'Час води'**
  String get notificationsWaterTime;

  /// No description provided for @notificationsWeightMonday.
  ///
  /// In uk, this message translates to:
  /// **'Зважування щопонеділка 09:00'**
  String get notificationsWeightMonday;

  /// No description provided for @notificationsWorkoutReminder.
  ///
  /// In uk, this message translates to:
  /// **'Нагадування про тренування'**
  String get notificationsWorkoutReminder;

  /// No description provided for @notificationsWorkoutTime.
  ///
  /// In uk, this message translates to:
  /// **'Час тренувань'**
  String get notificationsWorkoutTime;

  /// No description provided for @profileActivityHighSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Інтенсивні тренування 6–7 разів на тиждень.'**
  String get profileActivityHighSubtitle;

  /// No description provided for @profileActivityHighTitle.
  ///
  /// In uk, this message translates to:
  /// **'Активний'**
  String get profileActivityHighTitle;

  /// No description provided for @profileActivityLightSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Прогулянки, легкі тренування 1–3 рази на тиждень.'**
  String get profileActivityLightSubtitle;

  /// No description provided for @profileActivityLightTitle.
  ///
  /// In uk, this message translates to:
  /// **'Легкий'**
  String get profileActivityLightTitle;

  /// No description provided for @profileActivityModerateSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Тренування 3–5 разів на тиждень.'**
  String get profileActivityModerateSubtitle;

  /// No description provided for @profileActivityModerateTitle.
  ///
  /// In uk, this message translates to:
  /// **'Помірний'**
  String get profileActivityModerateTitle;

  /// No description provided for @profileActivitySedentarySubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Офіс, тренувань мало або немає.'**
  String get profileActivitySedentarySubtitle;

  /// No description provided for @profileActivitySedentaryTitle.
  ///
  /// In uk, this message translates to:
  /// **'Сидячий'**
  String get profileActivitySedentaryTitle;

  /// No description provided for @profileActivityVeryHighSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'Двічі на день або фізична робота.'**
  String get profileActivityVeryHighSubtitle;

  /// No description provided for @profileActivityVeryHighTitle.
  ///
  /// In uk, this message translates to:
  /// **'Спортивний'**
  String get profileActivityVeryHighTitle;

  /// No description provided for @profileCustomKcalLabel.
  ///
  /// In uk, this message translates to:
  /// **'Добова норма калорій, ккал'**
  String get profileCustomKcalLabel;

  /// No description provided for @profileCustomKcalValidation.
  ///
  /// In uk, this message translates to:
  /// **'Вкажіть добову норму калорій (800–8000)'**
  String get profileCustomKcalValidation;

  /// No description provided for @profileCustomSave.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get profileCustomSave;

  /// No description provided for @profileCustomSaved.
  ///
  /// In uk, this message translates to:
  /// **'Збережено'**
  String get profileCustomSaved;

  /// No description provided for @profileCustomSettingsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Власні налаштування'**
  String get profileCustomSettingsTitle;

  /// No description provided for @profileCustomWaterHelper.
  ///
  /// In uk, this message translates to:
  /// **'Наприклад 2000 мл'**
  String get profileCustomWaterHelper;

  /// No description provided for @profileCustomWaterLabel.
  ///
  /// In uk, this message translates to:
  /// **'Норма води, мл на день'**
  String get profileCustomWaterLabel;

  /// No description provided for @profileCustomWaterValidation.
  ///
  /// In uk, this message translates to:
  /// **'Норма води: 500–6000 мл'**
  String get profileCustomWaterValidation;

  /// No description provided for @profileEditEmailHelper.
  ///
  /// In uk, this message translates to:
  /// **'Зміна email незабаром у застосунку'**
  String get profileEditEmailHelper;

  /// No description provided for @profileEditEmailLabel.
  ///
  /// In uk, this message translates to:
  /// **'Email'**
  String get profileEditEmailLabel;

  /// No description provided for @profileEditNameLabel.
  ///
  /// In uk, this message translates to:
  /// **'Ім\'я'**
  String get profileEditNameLabel;

  /// No description provided for @profileEditSave.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get profileEditSave;

  /// No description provided for @profileEditSaved.
  ///
  /// In uk, this message translates to:
  /// **'Збережено'**
  String get profileEditSaved;

  /// No description provided for @profileEditTitle.
  ///
  /// In uk, this message translates to:
  /// **'Профіль'**
  String get profileEditTitle;

  /// No description provided for @profileGoalsActivityLevel.
  ///
  /// In uk, this message translates to:
  /// **'Рівень активності'**
  String get profileGoalsActivityLevel;

  /// No description provided for @profileGoalsBirthDate.
  ///
  /// In uk, this message translates to:
  /// **'Дата народження'**
  String get profileGoalsBirthDate;

  /// No description provided for @profileGoalsCurrentWeight.
  ///
  /// In uk, this message translates to:
  /// **'Поточна вага'**
  String get profileGoalsCurrentWeight;

  /// No description provided for @profileGoalsCurrentWeightDialog.
  ///
  /// In uk, this message translates to:
  /// **'Поточна вага (кг)'**
  String get profileGoalsCurrentWeightDialog;

  /// No description provided for @profileGoalsEstimatedNorm.
  ///
  /// In uk, this message translates to:
  /// **'Орієнтовна норма зараз: {kcal} ккал'**
  String profileGoalsEstimatedNorm(String kcal);

  /// No description provided for @profileGoalsFemale.
  ///
  /// In uk, this message translates to:
  /// **'Жіноча'**
  String get profileGoalsFemale;

  /// No description provided for @profileGoalsGainWeight.
  ///
  /// In uk, this message translates to:
  /// **'Набрати вагу'**
  String get profileGoalsGainWeight;

  /// No description provided for @profileGoalsGender.
  ///
  /// In uk, this message translates to:
  /// **'Стать'**
  String get profileGoalsGender;

  /// No description provided for @profileGoalsHeight.
  ///
  /// In uk, this message translates to:
  /// **'Зріст'**
  String get profileGoalsHeight;

  /// No description provided for @profileGoalsHeightDialog.
  ///
  /// In uk, this message translates to:
  /// **'Зріст (см)'**
  String get profileGoalsHeightDialog;

  /// No description provided for @profileGoalsHeightValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} см'**
  String profileGoalsHeightValue(String value);

  /// No description provided for @profileGoalsHeightWeight.
  ///
  /// In uk, this message translates to:
  /// **'Зріст і вага'**
  String get profileGoalsHeightWeight;

  /// No description provided for @profileGoalsLoseWeight.
  ///
  /// In uk, this message translates to:
  /// **'Схуднути'**
  String get profileGoalsLoseWeight;

  /// No description provided for @profileGoalsMainGoal.
  ///
  /// In uk, this message translates to:
  /// **'Основна ціль'**
  String get profileGoalsMainGoal;

  /// No description provided for @profileGoalsMaintain.
  ///
  /// In uk, this message translates to:
  /// **'Утримати вагу'**
  String get profileGoalsMaintain;

  /// No description provided for @profileGoalsMale.
  ///
  /// In uk, this message translates to:
  /// **'Чоловіча'**
  String get profileGoalsMale;

  /// No description provided for @profileGoalsPickDate.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть дату'**
  String get profileGoalsPickDate;

  /// No description provided for @profileGoalsPreferNotSay.
  ///
  /// In uk, this message translates to:
  /// **'Не хочу казати'**
  String get profileGoalsPreferNotSay;

  /// No description provided for @profileGoalsSave.
  ///
  /// In uk, this message translates to:
  /// **'Зберегти'**
  String get profileGoalsSave;

  /// No description provided for @profileGoalsSavedNorm.
  ///
  /// In uk, this message translates to:
  /// **'Збережено. Нова норма: {kcal} ккал/день'**
  String profileGoalsSavedNorm(String kcal);

  /// No description provided for @profileGoalsTargetWeight.
  ///
  /// In uk, this message translates to:
  /// **'Цільова вага'**
  String get profileGoalsTargetWeight;

  /// No description provided for @profileGoalsTargetWeightDialog.
  ///
  /// In uk, this message translates to:
  /// **'Цільова вага (кг)'**
  String get profileGoalsTargetWeightDialog;

  /// No description provided for @profileGoalsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Ціль і параметри'**
  String get profileGoalsTitle;

  /// No description provided for @profileGoalsWeightValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} кг'**
  String profileGoalsWeightValue(String value);

  /// No description provided for @profileNotificationsTitle.
  ///
  /// In uk, this message translates to:
  /// **'Поради та сповіщення'**
  String get profileNotificationsTitle;

  /// No description provided for @recipesCatalogBakedSalmon.
  ///
  /// In uk, this message translates to:
  /// **'Лосось запечений'**
  String get recipesCatalogBakedSalmon;

  /// No description provided for @recipesCatalogBorscht.
  ///
  /// In uk, this message translates to:
  /// **'Борщ український'**
  String get recipesCatalogBorscht;

  /// No description provided for @recipesCatalogBuckwheatVeg.
  ///
  /// In uk, this message translates to:
  /// **'Гречка з овочами'**
  String get recipesCatalogBuckwheatVeg;

  /// No description provided for @recipesCatalogCaesarSalad.
  ///
  /// In uk, this message translates to:
  /// **'Салат Цезар'**
  String get recipesCatalogCaesarSalad;

  /// No description provided for @recipesCatalogCheeseVarenyky.
  ///
  /// In uk, this message translates to:
  /// **'Вареники з сиром'**
  String get recipesCatalogCheeseVarenyky;

  /// No description provided for @recipesCatalogChickenBulgur.
  ///
  /// In uk, this message translates to:
  /// **'Куряча грудка з булгуром'**
  String get recipesCatalogChickenBulgur;

  /// No description provided for @recipesCatalogGrilledChicken.
  ///
  /// In uk, this message translates to:
  /// **'Куряча грудка гриль'**
  String get recipesCatalogGrilledChicken;

  /// No description provided for @recipesCatalogKcalTime.
  ///
  /// In uk, this message translates to:
  /// **'{kcal} ккал · {time}'**
  String recipesCatalogKcalTime(String kcal, String time);

  /// No description provided for @recipesCatalogOatmealBerries.
  ///
  /// In uk, this message translates to:
  /// **'Вівсянка з ягодами'**
  String get recipesCatalogOatmealBerries;

  /// No description provided for @recipesCatalogSyrniki.
  ///
  /// In uk, this message translates to:
  /// **'Сирники з йогуртом'**
  String get recipesCatalogSyrniki;

  /// No description provided for @recipesCatalogVeggieOmelet.
  ///
  /// In uk, this message translates to:
  /// **'Омлет з овочами'**
  String get recipesCatalogVeggieOmelet;

  /// No description provided for @recipesComingSoon.
  ///
  /// In uk, this message translates to:
  /// **'Рецепт буде доступний незабаром'**
  String get recipesComingSoon;

  /// No description provided for @recipesFavourites.
  ///
  /// In uk, this message translates to:
  /// **'Улюблені'**
  String get recipesFavourites;

  /// No description provided for @recipesFilterAll.
  ///
  /// In uk, this message translates to:
  /// **'Все'**
  String get recipesFilterAll;

  /// No description provided for @recipesFilterDishes.
  ///
  /// In uk, this message translates to:
  /// **'Страви'**
  String get recipesFilterDishes;

  /// No description provided for @recipesFilterMine.
  ///
  /// In uk, this message translates to:
  /// **'Мої'**
  String get recipesFilterMine;

  /// No description provided for @recipesFilterProducts.
  ///
  /// In uk, this message translates to:
  /// **'Продукти'**
  String get recipesFilterProducts;

  /// No description provided for @recipesFrequentSearches.
  ///
  /// In uk, this message translates to:
  /// **'Найчастіші запити'**
  String get recipesFrequentSearches;

  /// No description provided for @recipesNothingFound.
  ///
  /// In uk, this message translates to:
  /// **'Нічого не знайдено'**
  String get recipesNothingFound;

  /// No description provided for @recipesRecentSearches.
  ///
  /// In uk, this message translates to:
  /// **'Недавні пошуки'**
  String get recipesRecentSearches;

  /// No description provided for @recipesScreenTitle.
  ///
  /// In uk, this message translates to:
  /// **'Харчування'**
  String get recipesScreenTitle;

  /// No description provided for @recipesSearchHint.
  ///
  /// In uk, this message translates to:
  /// **'Шукати продукти, страви...'**
  String get recipesSearchHint;

  /// No description provided for @recipesTabMyDishes.
  ///
  /// In uk, this message translates to:
  /// **'Мої страви'**
  String get recipesTabMyDishes;

  /// No description provided for @recipesTabRecipes.
  ///
  /// In uk, this message translates to:
  /// **'Рецепти'**
  String get recipesTabRecipes;

  /// No description provided for @visionAddFoodButton.
  ///
  /// In uk, this message translates to:
  /// **'+ Додати'**
  String get visionAddFoodButton;

  /// No description provided for @visionAddFoodFailedGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося записати страву — уточни назву та калорії.'**
  String get visionAddFoodFailedGeneric;

  /// No description provided for @visionAddFoodFailedNamed.
  ///
  /// In uk, this message translates to:
  /// **'Не знайшов «{food}» і немає коректних даних для запису. Спробуй «Рецепти» або додай калорії.'**
  String visionAddFoodFailedNamed(String food);

  /// No description provided for @visionAskGramsDefault.
  ///
  /// In uk, this message translates to:
  /// **'Напиши, будь ласка, скільки грам або порцій — число або «тарілка», «порція», «склянка».'**
  String get visionAskGramsDefault;

  /// No description provided for @visionAskGramsFood.
  ///
  /// In uk, this message translates to:
  /// **'Скільки грам «{food}» ти зʼїв? Можна просто число.'**
  String visionAskGramsFood(String food);

  /// No description provided for @visionAskGramsGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Скільки грам або якої порції? Напиши число або «тарілка», «порція».'**
  String get visionAskGramsGeneric;

  /// No description provided for @visionAskGramsQuestion.
  ///
  /// In uk, this message translates to:
  /// **'Скільки грам {food} ти зʼїв?'**
  String visionAskGramsQuestion(String food);

  /// No description provided for @visionCamera.
  ///
  /// In uk, this message translates to:
  /// **'Камера'**
  String get visionCamera;

  /// No description provided for @visionClipboardEmpty.
  ///
  /// In uk, this message translates to:
  /// **'(Повідомлення без тексту)'**
  String get visionClipboardEmpty;

  /// No description provided for @visionClipboardPhoto.
  ///
  /// In uk, this message translates to:
  /// **'(Фото)'**
  String get visionClipboardPhoto;

  /// No description provided for @visionClose.
  ///
  /// In uk, this message translates to:
  /// **'Закрити'**
  String get visionClose;

  /// No description provided for @visionConfirmCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Добре, не записую.'**
  String get visionConfirmCancelled;

  /// No description provided for @visionCopied.
  ///
  /// In uk, this message translates to:
  /// **'Скопійовано'**
  String get visionCopied;

  /// No description provided for @visionCopy.
  ///
  /// In uk, this message translates to:
  /// **'Копіювати'**
  String get visionCopy;

  /// No description provided for @visionCopyMealFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося скопіювати прийом їжі. Перевір дати та назву прийому.'**
  String get visionCopyMealFailed;

  /// No description provided for @visionCopyMealRange.
  ///
  /// In uk, this message translates to:
  /// **'Скопіював {meal} з {sourceDate} на {days} днів ({fromDate} — {toDate}, {perDay} поз./день, {mode}).'**
  String visionCopyMealRange(
    String meal,
    String sourceDate,
    String days,
    String fromDate,
    String toDate,
    String perDay,
    String mode,
  );

  /// No description provided for @visionCopyMealSingle.
  ///
  /// In uk, this message translates to:
  /// **'{verb} {meal} з {sourceDate} на {targetDate} ({count} {countLabel}).'**
  String visionCopyMealSingle(
    String verb,
    String meal,
    String sourceDate,
    String targetDate,
    String count,
    String countLabel,
  );

  /// No description provided for @visionCopyMealSourceEmpty.
  ///
  /// In uk, this message translates to:
  /// **'У {meal} за {date} немає записів — нічого копіювати.'**
  String visionCopyMealSourceEmpty(String meal, String date);

  /// No description provided for @visionCopyModeAppend.
  ///
  /// In uk, this message translates to:
  /// **'додавання'**
  String get visionCopyModeAppend;

  /// No description provided for @visionCopyModeReplace.
  ///
  /// In uk, this message translates to:
  /// **'заміна'**
  String get visionCopyModeReplace;

  /// No description provided for @visionCopyVerbAppend.
  ///
  /// In uk, this message translates to:
  /// **'Додав'**
  String get visionCopyVerbAppend;

  /// No description provided for @visionCopyVerbReplace.
  ///
  /// In uk, this message translates to:
  /// **'Поставив'**
  String get visionCopyVerbReplace;

  /// No description provided for @visionCreateDishFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося створити страву — перевір інгредієнти та грамовки.'**
  String get visionCreateDishFailed;

  /// No description provided for @visionCreateDishNeedIngredients.
  ///
  /// In uk, this message translates to:
  /// **'Потрібні назва страви та інгредієнти з грамами.'**
  String get visionCreateDishNeedIngredients;

  /// No description provided for @visionDefaultDishName.
  ///
  /// In uk, this message translates to:
  /// **'Страва'**
  String get visionDefaultDishName;

  /// No description provided for @visionDefaultFoodName.
  ///
  /// In uk, this message translates to:
  /// **'цієї їжі'**
  String get visionDefaultFoodName;

  /// No description provided for @visionDefaultPhotoFoodName.
  ///
  /// In uk, this message translates to:
  /// **'Страва з фото'**
  String get visionDefaultPhotoFoodName;

  /// No description provided for @visionDisclaimer.
  ///
  /// In uk, this message translates to:
  /// **'Apri — AI-асистент. Може помилятися. Поради не замінюють консультацію лікаря.'**
  String get visionDisclaimer;

  /// No description provided for @visionDishCreatedGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Страву створено!'**
  String get visionDishCreatedGeneric;

  /// No description provided for @visionDishCreatedNamed.
  ///
  /// In uk, this message translates to:
  /// **'Страву «{name}» створено!'**
  String visionDishCreatedNamed(String name);

  /// No description provided for @visionDishSavedGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Страву збережено в «Мої страви».'**
  String get visionDishSavedGeneric;

  /// No description provided for @visionDishSavedNamed.
  ///
  /// In uk, this message translates to:
  /// **'Страву «{name}» збережено в «Мої страви».'**
  String visionDishSavedNamed(String name);

  /// No description provided for @visionEdit.
  ///
  /// In uk, this message translates to:
  /// **'Редагувати'**
  String get visionEdit;

  /// No description provided for @visionErrorBadDate.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося розпізнати дату. Напиши ДД.ММ.РРРР або «сьогодні» / «вчора».'**
  String get visionErrorBadDate;

  /// No description provided for @visionErrorBadOffset.
  ///
  /// In uk, this message translates to:
  /// **'Некоректне зміщення днів.'**
  String get visionErrorBadOffset;

  /// No description provided for @visionErrorDuringRecord.
  ///
  /// In uk, this message translates to:
  /// **'Помилка під час запису. Спробуй ще раз.'**
  String get visionErrorDuringRecord;

  /// No description provided for @visionErrorEmptyModelResponse.
  ///
  /// In uk, this message translates to:
  /// **'Порожня відповідь від моделі'**
  String get visionErrorEmptyModelResponse;

  /// No description provided for @visionErrorFutureDate.
  ///
  /// In uk, this message translates to:
  /// **'Дата не може бути в майбутньому. Обери сьогодні, вчора або минулу дату.'**
  String get visionErrorFutureDate;

  /// No description provided for @visionErrorMissingApiKey.
  ///
  /// In uk, this message translates to:
  /// **'Додайте GEMINI_API_KEY через --dart-define=GEMINI_API_KEY=...'**
  String get visionErrorMissingApiKey;

  /// No description provided for @visionErrorNoMetrics.
  ///
  /// In uk, this message translates to:
  /// **'Немає жодного параметра для збереження. Додай хоча б одне число.'**
  String get visionErrorNoMetrics;

  /// No description provided for @visionErrorNotAuthorized.
  ///
  /// In uk, this message translates to:
  /// **'Користувач не авторизований'**
  String get visionErrorNotAuthorized;

  /// No description provided for @visionErrorRecordFoodNamed.
  ///
  /// In uk, this message translates to:
  /// **'Не зміг записати «{food}» з такими даними. Перевір базу або калорії.'**
  String visionErrorRecordFoodNamed(String food);

  /// No description provided for @visionErrorRecordGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося записати — уточни назву або додай страву в «Рецепти».'**
  String get visionErrorRecordGeneric;

  /// No description provided for @visionErrorSaveDataFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти дані. Спробуй ще раз.'**
  String get visionErrorSaveDataFailed;

  /// No description provided for @visionErrorUnsupportedFunction.
  ///
  /// In uk, this message translates to:
  /// **'Функція не підтримується.'**
  String get visionErrorUnsupportedFunction;

  /// No description provided for @visionFoodAddedToJournal.
  ///
  /// In uk, this message translates to:
  /// **'{name} додано до щоденника!'**
  String visionFoodAddedToJournal(String name);

  /// No description provided for @visionFoodNotFoundGeneric.
  ///
  /// In uk, this message translates to:
  /// **'Не зміг знайти цю страву. Додай її вручну або через «Рецепти».'**
  String get visionFoodNotFoundGeneric;

  /// No description provided for @visionFoodNotFoundNamed.
  ///
  /// In uk, this message translates to:
  /// **'Не знайшов «{food}» у твоїх стравах і базі. Спробуй уточнити назву або «Рецепти».'**
  String visionFoodNotFoundNamed(String food);

  /// No description provided for @visionGallery.
  ///
  /// In uk, this message translates to:
  /// **'Галерея'**
  String get visionGallery;

  /// No description provided for @visionGramsValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} г'**
  String visionGramsValue(String value);

  /// No description provided for @visionHeaderSubtitle.
  ///
  /// In uk, this message translates to:
  /// **'AI асистент'**
  String get visionHeaderSubtitle;

  /// No description provided for @visionImageCuePhoto.
  ///
  /// In uk, this message translates to:
  /// **'фото'**
  String get visionImageCuePhoto;

  /// No description provided for @visionInputHint.
  ///
  /// In uk, this message translates to:
  /// **'Написати Apri...'**
  String get visionInputHint;

  /// No description provided for @visionKcalValue.
  ///
  /// In uk, this message translates to:
  /// **'{value} ккал'**
  String visionKcalValue(String value);

  /// No description provided for @visionMealGramsLine.
  ///
  /// In uk, this message translates to:
  /// **'{meal}  •  {grams} г'**
  String visionMealGramsLine(String meal, String grams);

  /// No description provided for @visionMeasurementLabelBiceps.
  ///
  /// In uk, this message translates to:
  /// **'обхват біцепса'**
  String get visionMeasurementLabelBiceps;

  /// No description provided for @visionMeasurementLabelCalf.
  ///
  /// In uk, this message translates to:
  /// **'обхват гомілки'**
  String get visionMeasurementLabelCalf;

  /// No description provided for @visionMeasurementLabelChest.
  ///
  /// In uk, this message translates to:
  /// **'обхват грудей'**
  String get visionMeasurementLabelChest;

  /// No description provided for @visionMeasurementLabelGeneric.
  ///
  /// In uk, this message translates to:
  /// **'вимір'**
  String get visionMeasurementLabelGeneric;

  /// No description provided for @visionMeasurementLabelHips.
  ///
  /// In uk, this message translates to:
  /// **'обхват стегон'**
  String get visionMeasurementLabelHips;

  /// No description provided for @visionMeasurementLabelNeck.
  ///
  /// In uk, this message translates to:
  /// **'обхват шиї'**
  String get visionMeasurementLabelNeck;

  /// No description provided for @visionMeasurementLabelWaist.
  ///
  /// In uk, this message translates to:
  /// **'обхват талії'**
  String get visionMeasurementLabelWaist;

  /// No description provided for @visionMeasurementLabelWeight.
  ///
  /// In uk, this message translates to:
  /// **'вагу'**
  String get visionMeasurementLabelWeight;

  /// No description provided for @visionMeasurementSaveFailed.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти вимір.'**
  String get visionMeasurementSaveFailed;

  /// No description provided for @visionMeasurementSavedLabel.
  ///
  /// In uk, this message translates to:
  /// **'Збережено {label}: {value}{unit}'**
  String visionMeasurementSavedLabel(String label, String value, String unit);

  /// No description provided for @visionMeasurementsSaved.
  ///
  /// In uk, this message translates to:
  /// **'✓ Збережено на {date}: {details}.'**
  String visionMeasurementsSaved(String date, String details);

  /// No description provided for @visionMetricBiceps.
  ///
  /// In uk, this message translates to:
  /// **'біцепс {value} см'**
  String visionMetricBiceps(String value);

  /// No description provided for @visionMetricCalf.
  ///
  /// In uk, this message translates to:
  /// **'гомілка {value} см'**
  String visionMetricCalf(String value);

  /// No description provided for @visionMetricChest.
  ///
  /// In uk, this message translates to:
  /// **'груди {value} см'**
  String visionMetricChest(String value);

  /// No description provided for @visionMetricHips.
  ///
  /// In uk, this message translates to:
  /// **'стегна {value} см'**
  String visionMetricHips(String value);

  /// No description provided for @visionMetricNeck.
  ///
  /// In uk, this message translates to:
  /// **'шия {value} см'**
  String visionMetricNeck(String value);

  /// No description provided for @visionMetricWaist.
  ///
  /// In uk, this message translates to:
  /// **'талія {value} см'**
  String visionMetricWaist(String value);

  /// No description provided for @visionMetricWeight.
  ///
  /// In uk, this message translates to:
  /// **'вага {value} кг'**
  String visionMetricWeight(String value);

  /// No description provided for @visionNo.
  ///
  /// In uk, this message translates to:
  /// **'Ні'**
  String get visionNo;

  /// No description provided for @visionNoPendingConfirmation.
  ///
  /// In uk, this message translates to:
  /// **'Немає очікуваного підтвердження.'**
  String get visionNoPendingConfirmation;

  /// No description provided for @visionPhotoAnalysisTitle.
  ///
  /// In uk, this message translates to:
  /// **'Аналіз фото'**
  String get visionPhotoAnalysisTitle;

  /// No description provided for @visionPhotoFoodMacrosLine.
  ///
  /// In uk, this message translates to:
  /// **'~{grams} г  •  {calories} ккал'**
  String visionPhotoFoodMacrosLine(String grams, String calories);

  /// No description provided for @visionPosPerDay.
  ///
  /// In uk, this message translates to:
  /// **'поз./день'**
  String get visionPosPerDay;

  /// No description provided for @visionPositionSingular.
  ///
  /// In uk, this message translates to:
  /// **'позиція'**
  String get visionPositionSingular;

  /// No description provided for @visionPositionsPlural.
  ///
  /// In uk, this message translates to:
  /// **'позицій'**
  String get visionPositionsPlural;

  /// No description provided for @visionQuickChipAnalyzeDay.
  ///
  /// In uk, this message translates to:
  /// **'Проаналізуй мій день'**
  String get visionQuickChipAnalyzeDay;

  /// No description provided for @visionQuickChipAteEggBreakfast.
  ///
  /// In uk, this message translates to:
  /// **'З\'їв яєчню на сніданок'**
  String get visionQuickChipAteEggBreakfast;

  /// No description provided for @visionQuickChipCopyYesterdayBreakfast.
  ///
  /// In uk, this message translates to:
  /// **'Скопіюй вчорашній сніданок'**
  String get visionQuickChipCopyYesterdayBreakfast;

  /// No description provided for @visionQuickChipLunchSuggestion.
  ///
  /// In uk, this message translates to:
  /// **'Що з\'їсти на обід?'**
  String get visionQuickChipLunchSuggestion;

  /// No description provided for @visionQuickChipWeighedMorning.
  ///
  /// In uk, this message translates to:
  /// **'Вранці зважився'**
  String get visionQuickChipWeighedMorning;

  /// No description provided for @visionRecordToJournal.
  ///
  /// In uk, this message translates to:
  /// **'Записати в щоденник'**
  String get visionRecordToJournal;

  /// No description provided for @visionRecordedFoodEnjoy.
  ///
  /// In uk, this message translates to:
  /// **'Записав «{food}» до {meal} — смачного!'**
  String visionRecordedFoodEnjoy(String food, String meal);

  /// No description provided for @visionRecordedFoodGrams.
  ///
  /// In uk, this message translates to:
  /// **'Записав «{food}» до {meal} — {grams} г.'**
  String visionRecordedFoodGrams(String food, String meal, String grams);

  /// No description provided for @visionRecordedToJournal.
  ///
  /// In uk, this message translates to:
  /// **'Записав у щоденник.'**
  String get visionRecordedToJournal;

  /// No description provided for @visionSaveFailedShort.
  ///
  /// In uk, this message translates to:
  /// **'Не вдалося зберегти.'**
  String get visionSaveFailedShort;

  /// No description provided for @visionSavedShort.
  ///
  /// In uk, this message translates to:
  /// **'✓ Збережено.'**
  String get visionSavedShort;

  /// No description provided for @visionSavedToJournal.
  ///
  /// In uk, this message translates to:
  /// **'✅ Записано в щоденник!'**
  String get visionSavedToJournal;

  /// No description provided for @visionSavedToMyDishes.
  ///
  /// In uk, this message translates to:
  /// **'Збережено в «Мої страви»'**
  String get visionSavedToMyDishes;

  /// No description provided for @visionSettingsSoon.
  ///
  /// In uk, this message translates to:
  /// **'Налаштування — незабаром'**
  String get visionSettingsSoon;

  /// No description provided for @visionSpeakNow.
  ///
  /// In uk, this message translates to:
  /// **'Говоріть…'**
  String get visionSpeakNow;

  /// No description provided for @visionSpeechUnavailable.
  ///
  /// In uk, this message translates to:
  /// **'Розпізнавання мови недоступне'**
  String get visionSpeechUnavailable;

  /// No description provided for @visionTodayStats.
  ///
  /// In uk, this message translates to:
  /// **'Ось статистика на сьогодні: {calories} ккал із приблизно {target} ккал (залишилось близько {left} ккал). Білки ~{protein} г, жири ~{fat} г, вуглеводи ~{carbs} г.'**
  String visionTodayStats(
    String calories,
    String target,
    String left,
    String protein,
    String fat,
    String carbs,
  );

  /// No description provided for @visionTypingAnalyzingDiet.
  ///
  /// In uk, this message translates to:
  /// **'Apri аналізує твій раціон...'**
  String get visionTypingAnalyzingDiet;

  /// No description provided for @visionTypingCountingCalories.
  ///
  /// In uk, this message translates to:
  /// **'Apri рахує калорії...'**
  String get visionTypingCountingCalories;

  /// No description provided for @visionTypingDefault.
  ///
  /// In uk, this message translates to:
  /// **'Apri пише відповідь...'**
  String get visionTypingDefault;

  /// No description provided for @visionTypingRecordingJournal.
  ///
  /// In uk, this message translates to:
  /// **'Apri записує в щоденник...'**
  String get visionTypingRecordingJournal;

  /// No description provided for @visionTypingSearchingRecipes.
  ///
  /// In uk, this message translates to:
  /// **'Apri шукає рецепти...'**
  String get visionTypingSearchingRecipes;

  /// No description provided for @visionUnknownConfirmationType.
  ///
  /// In uk, this message translates to:
  /// **'Невідомий тип підтвердження.'**
  String get visionUnknownConfirmationType;

  /// No description provided for @visionWelcomeMessage.
  ///
  /// In uk, this message translates to:
  /// **'Привіт! Я Apri — допомагаю з харчуванням і щоденником. Розкажи що їв сьогодні або запитай про калорії та вагу.\n\nНагадую: я можу помилятися; рішення про здоров\'я — з лікарем.'**
  String get visionWelcomeMessage;

  /// No description provided for @visionYes.
  ///
  /// In uk, this message translates to:
  /// **'Так'**
  String get visionYes;

  /// No description provided for @searchMyDishesHint.
  ///
  /// In uk, this message translates to:
  /// **'Шукати мої страви'**
  String get searchMyDishesHint;

  /// No description provided for @createDishTooltip.
  ///
  /// In uk, this message translates to:
  /// **'Створити страву'**
  String get createDishTooltip;

  /// No description provided for @loadErrorWithDetail.
  ///
  /// In uk, this message translates to:
  /// **'Помилка завантаження: {error}'**
  String loadErrorWithDetail(String error);

  /// No description provided for @loadErrorCheckInternet.
  ///
  /// In uk, this message translates to:
  /// **'Помилка завантаження. Перевірте інтернет.'**
  String get loadErrorCheckInternet;

  /// No description provided for @noDishesYet.
  ///
  /// In uk, this message translates to:
  /// **'Ще немає страв'**
  String get noDishesYet;

  /// No description provided for @createFirstDishHint.
  ///
  /// In uk, this message translates to:
  /// **'Створіть першу страву\nабо попросіть Apri'**
  String get createFirstDishHint;

  /// No description provided for @pickIngredientTitle.
  ///
  /// In uk, this message translates to:
  /// **'Оберіть інгредієнт'**
  String get pickIngredientTitle;

  /// No description provided for @searchTitle.
  ///
  /// In uk, this message translates to:
  /// **'Пошук'**
  String get searchTitle;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In uk, this message translates to:
  /// **'Скасовано користувачем'**
  String get googleSignInCancelled;

  /// No description provided for @copyTooManyDays.
  ///
  /// In uk, this message translates to:
  /// **'Занадто багато днів для копіювання (макс. {max})'**
  String copyTooManyDays(String max);

  /// No description provided for @noCalorieData.
  ///
  /// In uk, this message translates to:
  /// **'Немає даних про калорії'**
  String get noCalorieData;

  /// No description provided for @kcalPer100gManual.
  ///
  /// In uk, this message translates to:
  /// **'{kcal} ккал / 100 г · вручну'**
  String kcalPer100gManual(String kcal);

  /// No description provided for @kcalPer100gLocal.
  ///
  /// In uk, this message translates to:
  /// **'{kcal} ккал / 100 г · локально'**
  String kcalPer100gLocal(String kcal);

  /// No description provided for @oneServing.
  ///
  /// In uk, this message translates to:
  /// **'1 порція'**
  String get oneServing;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
