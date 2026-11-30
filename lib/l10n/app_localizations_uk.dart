// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get navJournal => 'Щоденник';

  @override
  String get navProgress => 'Прогрес';

  @override
  String get navRecipes => 'Рецепти';

  @override
  String get navProfile => 'Профіль';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get messagesCard => 'Повідомлення';

  @override
  String get tipsCard => 'Поради';

  @override
  String get supportServiceFullWidth => 'ℹ️ Довідкова служба';

  @override
  String get supportDialogTitle => 'Довідкова служба';

  @override
  String get supportDialogBody =>
      'Зв\'яжіться з підтримкою через email у застосунку або на сайті. Ми відповімо протягом робочого дня.';

  @override
  String get ok => 'OK';

  @override
  String get sectionSettings => 'Налаштування';

  @override
  String get sectionAccount => 'Акаунт';

  @override
  String get tileProfileTitle => 'Профіль';

  @override
  String get tileProfileSubtitle => 'Електронна адреса, зміна пароля, інфо…';

  @override
  String get tileGoalsTitle => 'Ціль і параметри';

  @override
  String get tileGoalsSubtitle => 'Стать, рік народження, ціль, цільова вага';

  @override
  String get tileNotificationsTitle => 'Поради та сповіщення';

  @override
  String get tileNotificationsSubtitle => 'Поради в раціоні, сповіщення';

  @override
  String get tileCustomSettingsTitle => 'Власні налаштування';

  @override
  String get tileCustomSettingsSubtitle =>
      'Добова норма калорій, питний режим, б…';

  @override
  String get tileAppTitle => 'Застосунок';

  @override
  String get tileAppSubtitle => 'Вигляд і мова';

  @override
  String get signOut => 'Вийти';

  @override
  String get deleteAccount => 'Видалити акаунт';

  @override
  String get deleteAccountConfirmTitle => 'Видалити акаунт?';

  @override
  String get deleteAccountConfirmBody =>
      'Усі дані профілю будуть видалені. Цю дію не можна скасувати.';

  @override
  String get cancel => 'Скасувати';

  @override
  String get delete => 'Видалити';

  @override
  String get deleteAccountFailedPrefix => 'Не вдалося видалити акаунт:';

  @override
  String get deleteAccountFailedSuffix =>
      'Спробуйте вийти й увійти знову, якщо минуло багато часу.';

  @override
  String get inboxTitle => 'Повідомлення';

  @override
  String get inboxPlaceholder =>
      'Тут з\'являтимуться повідомлення від ApriGoal.';

  @override
  String get tipsTitle => 'Поради';

  @override
  String get tipsPlaceholder =>
      'Короткі поради щодо раціону та руху з\'являться тут.';

  @override
  String get appAppearanceTitle => 'Застосунок';

  @override
  String get languageSectionTitle => 'Мова інтерфейсу';

  @override
  String get languageUkrainian => 'Українська';

  @override
  String get languageEnglish => 'English';

  @override
  String get accountDisabled => 'Обліковий запис вимкнено.';

  @override
  String get activityHighSubtitle =>
      'Інтенсивні тренування 6–7 разів на тиждень.';

  @override
  String get activityHighTitle => 'Активний';

  @override
  String get activityLightSubtitle =>
      'Прогулянки, легкі тренування 1–3 рази на тиждень.';

  @override
  String get activityLightTitle => 'Легкий';

  @override
  String get activityModerateSubtitle => 'Тренування 3–5 разів на тиждень.';

  @override
  String get activityModerateTitle => 'Помірний';

  @override
  String get activitySedentarySubtitle => 'Офіс, тренувань мало або немає.';

  @override
  String get activitySedentaryTitle => 'Сидячий';

  @override
  String get activityStepSubtitle =>
      'В середньому — окремі сплески врахуємо потім.';

  @override
  String get activityStepTitle => 'Який ваш типовий тиждень?';

  @override
  String get activityVeryHighSubtitle => 'Двічі на день або фізична робота.';

  @override
  String get activityVeryHighTitle => 'Спортивний';

  @override
  String get alreadyRegistered => 'Вже зареєстровані? ';

  @override
  String apriIntroHeader(String current, String total) {
    return 'ЗНАЙОМСТВО З APRI · $current / $total';
  }

  @override
  String get apriIntroSlide1Body =>
      'Скажіть Apri, що ви їли. Вона знайде продукт, уточнить грами і запише в потрібний прийом їжі — у день, що зараз відкритий у щоденнику.';

  @override
  String get apriIntroSlide1Example1 =>
      'зʼїла дві скибки хліба з авокадо і еспресо';

  @override
  String get apriIntroSlide1Example2 => 'скопіюй вчорашній обід на сьогодні';

  @override
  String get apriIntroSlide1Title => 'Голос або текст — пишіть як людині';

  @override
  String get apriIntroSlide2Body =>
      'Apri ловить штрих-код автоматично. Для тарілки чи етикетки натисніть кнопку знімки.';

  @override
  String get apriIntroSlide2Example1 => 'штрих-код шоколадки';

  @override
  String get apriIntroSlide2Example2 => 'фото тарілки борщу';

  @override
  String get apriIntroSlide2Example3 => 'фото етикетки йогурту';

  @override
  String get apriIntroSlide2Title => 'Камера — тарілка, етикетка або штрих-код';

  @override
  String get apriIntroSlide3Body =>
      'Apri збереже ваш рецепт борщу, додасть склянку води чи зафіксує ранкову вагу — просто скажіть або напишіть.';

  @override
  String get apriIntroSlide3Example1 =>
      'створи рецепт борщу: 500 г буряка, 300 г капусти…';

  @override
  String get apriIntroSlide3Example2 => 'склянка води';

  @override
  String get apriIntroSlide3Example3 => 'вранці зважився — 65.3 кг';

  @override
  String get apriIntroSlide3Title => 'Не лише їжа — рецепти, вода, заміри';

  @override
  String get apriIntroSlide4Body =>
      'Якщо ви нещодавно записали «борщ зі свининою» 250 г, наступного разу достатньо написати просто «борщ» — Apri візьме той самий варіант.';

  @override
  String get apriIntroSlide4Example1 => 'вівсянка';

  @override
  String get apriIntroSlide4Example2 => 'знов борщ';

  @override
  String get apriIntroSlide4Title => 'Памʼять щоденника — знає ваші звички';

  @override
  String get apriIntroSlide5Badge => '⭐ PREMIUM';

  @override
  String get apriIntroSlide5Body =>
      'Окрім білків, жирів і вуглеводів рахуються клітковина, цукри, натрій і насичені жири.';

  @override
  String get apriIntroSlide5Example1 => 'скільки клітковини в борщі?';

  @override
  String get apriIntroSlide5Example2 => 'цукри в моєму сніданку';

  @override
  String get apriIntroSlide5Title =>
      'Не лише калорії — клітковина, цукри, натрій';

  @override
  String get apriIntroSlide6Badge => '👑 MAX';

  @override
  String get apriIntroSlide6Body =>
      'Розкажіть Apri про алергії, дієту або стани здоровʼя — вона памʼятатиме між сесіями і адаптуватиме поради.';

  @override
  String get apriIntroSlide6Example1 => 'запамʼятай, я вегетаріанка';

  @override
  String get apriIntroSlide6Example2 => 'запамʼятай, у мене алергія на арахіс';

  @override
  String get apriIntroSlide6Title => 'Постійна памʼять';

  @override
  String get apriIntroSlide7Body =>
      'Починайте з будь-чого — запишіть перший прийом їжі або просто привітайтесь.';

  @override
  String get apriIntroSlide7Title => 'Готово! Apri чекає на вас.';

  @override
  String authErrorWithCode(String code) {
    return 'Помилка авторизації ($code)';
  }

  @override
  String get back => 'Назад';

  @override
  String get backToSignIn => 'Повернутись до входу';

  @override
  String get begin => 'Почати';

  @override
  String get birthDateStepSubtitle =>
      'Потрібна для точнішої оцінки метаболізму.';

  @override
  String get birthDateStepTitle => 'Дата народження';

  @override
  String bmrTdeeLine(String bmr, String tdee) {
    return 'BMR: $bmr ккал · TDEE ≈ $tdee ккал';
  }

  @override
  String get calculatingSubtitle => 'Обчислюємо BMR та добову ціль';

  @override
  String get calculatingTitle => 'Розраховуємо план';

  @override
  String get changePasswordFailedRetry =>
      'Не вдалося змінити пароль. Спробуйте ще раз.';

  @override
  String changePasswordFailedWithCode(String code) {
    return 'Не вдалося змінити пароль ($code)';
  }

  @override
  String get currentWeightDialogTitle => 'Поточна вага (кг)';

  @override
  String get dailyTargetLabel => 'ДЕННА ЦІЛЬ';

  @override
  String get datePlaceholder => 'дд.мм.рррр';

  @override
  String get done => 'Готово';

  @override
  String get emailAlreadyInUse => 'Цей email уже зареєстровано.';

  @override
  String get emailNotVerifiedYet =>
      'Email ще не підтверджено. Перевірте пошту та спробуйте знову.';

  @override
  String emailSentBody(String email) {
    return 'Перевірте $email\nта перейдіть за посиланням';
  }

  @override
  String get emailSentTitle => 'Лист надіслано!';

  @override
  String get enterEmail => 'Введіть електронну пошту.';

  @override
  String get enterName => 'Введіть ім\'я.';

  @override
  String get enterValidEmail => 'Введіть коректну електронну пошту';

  @override
  String get expiredActionCode => 'Посилання застаріло. Запросіть новий лист.';

  @override
  String get forgotPasswordLink => 'Забули?';

  @override
  String get forgotPasswordSubtitle =>
      'Введіть email і ми надішлемо посилання для скидання';

  @override
  String get forgotPasswordTitle => 'Забули пароль?';

  @override
  String fromWeight(String weight) {
    return 'від $weight кг';
  }

  @override
  String get genderFemale => 'Жіноча';

  @override
  String get genderMale => 'Чоловіча';

  @override
  String get genderStepTitle => 'Стать';

  @override
  String genericErrorWithCode(String code) {
    return 'Помилка ($code)';
  }

  @override
  String get goToJournal => 'Перейти у щоденник';

  @override
  String get goalGainSubtitle => 'Контрольований профіцит для рекомпозиції.';

  @override
  String get goalGainTitle => 'Набрати вагу';

  @override
  String get goalLoseSubtitle =>
      'Помірний дефіцит. Стабільно й без виснаження.';

  @override
  String get goalLoseTitle => 'Схуднути';

  @override
  String get goalMaintainSubtitle =>
      'Їсти на підтримку. Слідкувати — щоб бути в курсі.';

  @override
  String get goalMaintainTitle => 'Утримати вагу';

  @override
  String get goalStepTitle => 'Яка у вас основна ціль?';

  @override
  String get heightDialogTitle => 'Зріст (см)';

  @override
  String get heightWeightStepSubtitle =>
      'Постав свої числа. Зміни ваги фіксуватимеш у щоденнику.';

  @override
  String get heightWeightStepTitle => 'Зріст і поточна вага';

  @override
  String get iVerified => 'Я підтвердив';

  @override
  String get invalidActionCode => 'Невірне або вже використане посилання.';

  @override
  String get invalidCredential => 'Невірні облікові дані.';

  @override
  String get invalidEmailFormat => 'Невірний формат email.';

  @override
  String get invalidResetLink => 'Невірне посилання для скидання пароля.';

  @override
  String get labelConfirmPassword => 'ПІДТВЕРДИТИ ПАРОЛЬ';

  @override
  String get labelCurrentWeight => 'ПОТОЧНА ВАГА';

  @override
  String get labelEmail => 'ЕЛЕКТРОННА ПОШТА';

  @override
  String get labelHeight => 'ЗРІСТ';

  @override
  String get labelName => 'ІМ\'Я';

  @override
  String get labelNewPassword => 'НОВИЙ ПАРОЛЬ';

  @override
  String get labelPassword => 'ПАРОЛЬ';

  @override
  String get landingBenefit1Subtitle =>
      'Числа — з фізіології, а не з фітнес-фольклору.';

  @override
  String get landingBenefit1Title => 'Наукова база';

  @override
  String get landingBenefit2Subtitle =>
      'Записуй їжу текстом — Apri розбереться зі всім.';

  @override
  String get landingBenefit2Title => 'Apri — твій AI асистент';

  @override
  String get landingBenefit3Subtitle =>
      'Схуднути, утримати, набрати — змінюйте мету коли потрібно.';

  @override
  String get landingBenefit3Title => 'Твій темп';

  @override
  String get landingFooter =>
      'Близько 2 хвилин · будь-який крок можна пропустити · все можна змінити пізніше';

  @override
  String get landingRibbon => 'ДВІ ХВИЛИНИ · НІЧОГО ЗАЙВОГО';

  @override
  String get landingTagline =>
      'AI-компаньйон який відкриває твій шлях до здоров\'я.\nНалаштуємо під тебе.';

  @override
  String get landingWelcomePrefix => 'Ласкаво просимо в';

  @override
  String get loginSubtitle => 'Продовжимо з того ж місця.';

  @override
  String get loginTitle => 'З поверненням';

  @override
  String get macroCarbs => 'ВУГЛ';

  @override
  String get macroFat => 'ЖИР';

  @override
  String macroGrams(String grams) {
    return '$gramsг';
  }

  @override
  String get macroProtein => 'БІЛ';

  @override
  String get meetApri => 'Знайомство з Apri →';

  @override
  String get nameMinLength => 'Ім\'я має містити щонайменше 2 символи';

  @override
  String get nameTooLong => 'Ім\'я занадто довге';

  @override
  String get newPasswordSubtitle =>
      'Придумайте новий пароль для вашого акаунту';

  @override
  String get newPasswordTitle => 'Новий пароль';

  @override
  String get next => 'Далі ›';

  @override
  String get nextShort => 'Далі';

  @override
  String get noAccount => 'Немає акаунту? ';

  @override
  String get noArguments => 'Немає аргументів';

  @override
  String get noProductData => 'Немає даних продукту';

  @override
  String get operationNotAllowed =>
      'Цей спосіб входу вимкнено в консолі Firebase.';

  @override
  String get orDivider => 'АБО';

  @override
  String get passwordMinLength => 'Пароль має містити щонайменше 6 символів.';

  @override
  String get passwordResetSuccess => 'Пароль успішно оновлено';

  @override
  String get passwordsDoNotMatch => 'Паролі не збігаються.';

  @override
  String get recommendedOption => 'Рекомендований варіант';

  @override
  String get refreshStatusFailed =>
      'Не вдалося оновити статус. Спробуйте ще раз.';

  @override
  String get registerSubtitle => 'Хвилина — і твій щоденник готовий.';

  @override
  String get registerTitle => 'Почнімо';

  @override
  String get rememberMe => 'Запам\'ятати мене';

  @override
  String get resend => 'Надіслати ще раз';

  @override
  String resendWithCooldown(String seconds) {
    return 'Надіслати ще раз ($secondsс)';
  }

  @override
  String get resultEyebrow => '+ ВАШІ ЧИСЛА';

  @override
  String get resultFooter =>
      'Це стартові числа. Підлаштуємо їх після першого тижня — за відгуками та щоденником.';

  @override
  String get resultGoalGainSubtitle =>
      'Додамо збалансований надлишок енергії для набору.';

  @override
  String get resultGoalLoseSubtitle =>
      'Побудуємо день навколо легкого дефіциту калорій — без різких обмежень.';

  @override
  String get resultGoalMaintainSubtitle =>
      'Триматимемо поточну вагу з ясним орієнтиром щодня.';

  @override
  String get resultTitle => 'Ось ваш денний план.';

  @override
  String get save => 'Зберегти';

  @override
  String get send => 'Надіслати';

  @override
  String get sendEmailFailedRetry =>
      'Не вдалося надіслати лист. Спробуйте ще раз.';

  @override
  String sendEmailFailedWithCode(String code) {
    return 'Не вдалося надіслати лист ($code)';
  }

  @override
  String get sendVerificationFailed =>
      'Не вдалося надіслати лист. Спробуйте пізніше.';

  @override
  String get signIn => 'Увійти';

  @override
  String get signInWithGoogle => 'Увійти через Google';

  @override
  String get signUp => 'Зареєструватися';

  @override
  String get targetWeightDialogTitle => 'Цільова вага (кг)';

  @override
  String get targetWeightStepSubtitle =>
      'Цільова вага. Реалістично — краще, ніж швидко.';

  @override
  String get targetWeightStepTitle => 'До якої ваги йдемо?';

  @override
  String get timeoutExceeded => 'Час очікування вичерпано';

  @override
  String get tooManyRequests => 'Забагато спроб. Спробуйте пізніше.';

  @override
  String get unitCm => 'см';

  @override
  String get unitKcal => ' ккал';

  @override
  String get unitKg => 'кг';

  @override
  String unknownError(String error) {
    return 'Невідома помилка: $error';
  }

  @override
  String get userNotFound => 'Користувача з таким email не знайдено.';

  @override
  String get verificationEmailResent =>
      'Лист підтвердження надіслано повторно.';

  @override
  String get verifyEmailBodyNoEmail =>
      'Ми надіслали лист на вашу пошту. Відкрийте посилання в листі, потім натисніть «Я підтвердив».';

  @override
  String verifyEmailBodyWithEmail(String email) {
    return 'Ми надіслали лист на $email. Відкрийте посилання в листі, потім натисніть «Я підтвердив».';
  }

  @override
  String get verifyEmailTitle => 'Підтвердіть email';

  @override
  String get weakPassword => 'Пароль занадто слабкий (мін. 6 символів).';

  @override
  String weightDiffNegative(String diff) {
    return '$diff кг';
  }

  @override
  String weightDiffPositive(String diff) {
    return '+$diff кг';
  }

  @override
  String get weightHintExample => 'напр. 71.5';

  @override
  String get wrongPassword => 'Невірний пароль.';

  @override
  String get activityCycling => 'Вело';

  @override
  String activityKcalEstimate(String kcal) {
    return '~$kcal ккал';
  }

  @override
  String get activityRunning => 'Біг';

  @override
  String get activitySectionHint =>
      'Обери тип навантаження та збережи оцінку спалювання.';

  @override
  String get activityStrength => 'Силові';

  @override
  String get activitySwimming => 'Плавання';

  @override
  String get activityTitle => 'Активність';

  @override
  String get activityWalking => 'Ходьба';

  @override
  String get activityYoga => 'Йога';

  @override
  String get add => 'Додати';

  @override
  String get addIngredientsHint => 'Додайте інгредієнти';

  @override
  String get addMeasurementRecords => 'Додайте записи вимірювань';

  @override
  String get addMoreDaysForTrend =>
      'Додай виміри в інший день щоб побачити динаміку';

  @override
  String get addPhoto => 'Додати фото';

  @override
  String get addToDiaryTitle => 'Додати в щоденник';

  @override
  String addToMeal(String meal) {
    return 'Додати до $meal';
  }

  @override
  String get addTooltip => 'Додати';

  @override
  String get addWaterTitle => 'Додати воду';

  @override
  String get addedToDiary => 'Додано в щоденник';

  @override
  String get badge7DayStreak => '7 днів поспіль';

  @override
  String get badgeDone => 'Виконано';

  @override
  String get badgeFirstEntry => 'Перший запис';

  @override
  String get badgeFirstKilogram => 'Перший кілограм';

  @override
  String get badgeInProgress => 'В процесі';

  @override
  String get badgeLocked => 'Заблоковано';

  @override
  String get badgeWaterBalance => 'Водний баланс';

  @override
  String get badgesTab => 'Відзнаки';

  @override
  String get barcodeProductNotFound =>
      'Продукт не знайдено. Спробуйте ввести вручну.';

  @override
  String get barcodeTooltip => 'Штрихкод';

  @override
  String get biceps => 'Біцепс';

  @override
  String get bmi => 'ІМТ';

  @override
  String get bmiDialogTitle => 'Індекс маси тіла (ІМТ)';

  @override
  String get bmiFormula => 'ІМТ = вага (кг) / зріст² (м)';

  @override
  String get bmiNormal => 'Норма';

  @override
  String get bmiObese => 'Ожиріння';

  @override
  String get bmiOverweight => 'Надмірна вага';

  @override
  String bmiRangeRow(String range, String label) {
    return '$range — $label';
  }

  @override
  String get bmiUnderweight => 'Недостатня вага';

  @override
  String get bodyMeasurements => 'Виміри тіла';

  @override
  String get calf => 'Гомілка';

  @override
  String get calories => 'Калорії';

  @override
  String get caloriesChart => 'Калорії';

  @override
  String get caloriesKcal => '🔥 Калорії (ккал)';

  @override
  String get carbs => 'Вуглеводи';

  @override
  String get carbsG => '🌾 Вуглеводи (г)';

  @override
  String get carbsShort => 'вугл.';

  @override
  String get changeQuantity => 'Змінити кількість';

  @override
  String get chest => 'Груди';

  @override
  String get cholesterolMg => 'Холестерин (мг)';

  @override
  String get close => 'Закрити';

  @override
  String get consumptionLabel => 'Споживання';

  @override
  String get cookingTab => 'Приготування';

  @override
  String get createCustomDish => 'Створити власну страву';

  @override
  String get createDishTitle => 'Створити страву';

  @override
  String get dataUnavailable => 'Дані недоступні';

  @override
  String get datePickerHelp => 'Оберіть день';

  @override
  String get defaultDishName => 'Страва';

  @override
  String get deleted => 'Видалено';

  @override
  String get detailedNutrients => 'Детальні поживні речовини';

  @override
  String get detailsTooltip => 'Деталі';

  @override
  String get diaryToday => 'Щоденник сьогодні';

  @override
  String get diaryTodaySelected => '✓ Щоденник сьогодні';

  @override
  String get dishNameHint => 'Назва страви';

  @override
  String get dishSaved => 'Страву збережено!';

  @override
  String get emptyMeal => 'Поки порожньо';

  @override
  String entrySubtitle(String name, String calories) {
    return '$name • $calories ккал';
  }

  @override
  String entrySubtitleWithGrams(String name, String grams, String calories) {
    return '$name — $gramsг • $calories ккал';
  }

  @override
  String get fat => 'Жири';

  @override
  String get fatG => '🧈 Жири (г)';

  @override
  String get fatsShort => 'жири';

  @override
  String get favourites => 'Улюблені';

  @override
  String get fiber => 'Волокна';

  @override
  String get fiberG => 'Волокна (г)';

  @override
  String foodAddedToMeal(String name, String meal) {
    return '$name додано до $meal';
  }

  @override
  String get foodAdditivesTab => 'ХАРЧОВІ ДОБАВКИ';

  @override
  String get frequentSearches => 'Найчастіші запити';

  @override
  String get friendFallback => 'друже';

  @override
  String get goal => 'Ціль';

  @override
  String get gotIt => 'Зрозуміло';

  @override
  String get gramsLabel => 'Грами';

  @override
  String get height => 'Зріст';

  @override
  String heightValue(String value) {
    return '$value см';
  }

  @override
  String get hips => 'Стегна';

  @override
  String get howManyGrams => 'Скільки грам додати?';

  @override
  String ingredientLine(String grams, String kcal) {
    return '$gramsг · $kcal ккал';
  }

  @override
  String get ingredients => 'Інгредієнти';

  @override
  String get ingredientsTab => 'Інгредієнти';

  @override
  String kcalPer100g(String kcal) {
    return '$kcal ккал / 100 г';
  }

  @override
  String kcalPerServing(String calories) {
    return '$calories ккал / порція';
  }

  @override
  String kcalRing(String consumed, String limit) {
    return '$consumed / $limit ккал';
  }

  @override
  String get kcalShort => 'ккал';

  @override
  String kcalValue(String value) {
    return '$value ккал';
  }

  @override
  String get logParameters => 'Запис параметрів';

  @override
  String get logViaApri => 'Записати через Apri';

  @override
  String get logViaApriSubtitle => 'Фото та оцінка нейромережею';

  @override
  String get logWeight => 'Записати вагу';

  @override
  String get logWeightManual => 'Ввести вагу вручну';

  @override
  String get macroCarbsInfo =>
      'Рекомендована ціль береться з вашого профілю (users/targetCarbsG).';

  @override
  String get macroCarbsShort => 'ВУГЛ';

  @override
  String get macroCarbsTitle => 'Вуглеводи';

  @override
  String get macroFatInfo =>
      'Рекомендована ціль береться з вашого профілю (users/targetFatG).';

  @override
  String get macroFatShort => 'ЖИР';

  @override
  String get macroFatTitle => 'Жири';

  @override
  String get macroProteinInfo =>
      'Рекомендована ціль береться з вашого профілю (users/targetProteinG).';

  @override
  String get macroProteinShort => 'БІЛ';

  @override
  String get macroProteinTitle => 'Білки';

  @override
  String macroRow(String label, String current, String goal) {
    return '$label: $current/$goalг';
  }

  @override
  String macroValue(String label, String value) {
    return '$label: $value г';
  }

  @override
  String get mainNutrients => 'Основні поживні речовини';

  @override
  String get manualEntry => 'Записати значення';

  @override
  String get manualEntryTitle => 'Записати значення';

  @override
  String get mealBreakfast => 'Сніданок';

  @override
  String get mealDinner => 'Вечеря';

  @override
  String get mealLunch => 'Обід';

  @override
  String get mealSnack => 'Перекус';

  @override
  String get mealSnack2 => 'Другий перекус';

  @override
  String get mealSnack3 => 'Третій перекус';

  @override
  String get mealTypeLabel => 'Прийом їжі';

  @override
  String get mealsSectionTitle => 'Прийоми їжі';

  @override
  String get measurementsSection => 'Вимірювання';

  @override
  String get myDishes => 'Мої страви';

  @override
  String get myDishesSelected => '✓ Мої страви';

  @override
  String get myMetrics => 'Мої показники';

  @override
  String get myProgress => 'Мій прогрес';

  @override
  String get neck => 'Шия';

  @override
  String get newGramsTitle => 'Нові грами';

  @override
  String get noCaloriesPer100g => 'Немає даних про калорії на 100 г';

  @override
  String get noSavedDishes => 'У журналі ще немає збережених страв.';

  @override
  String get notEnoughChartData => 'Недостатньо даних для графіка';

  @override
  String get notEnoughData => 'Недостатньо даних';

  @override
  String get nothingFound => 'Нічого не знайдено';

  @override
  String get nutritionPer100g => 'Харчова цінність (на 100г)';

  @override
  String get nutritionalValueTab => 'ХАРЧОВА ЦІННІСТЬ';

  @override
  String get parametersUpdated => 'Параметри успішно оновлено!';

  @override
  String get period30d => '30д';

  @override
  String get period7d => '7д';

  @override
  String get period90d => '90д';

  @override
  String get periodAll => 'Все';

  @override
  String get potassiumMg => 'Калій (мг)';

  @override
  String get productOrDishNameHint => 'Назва продукту або страви';

  @override
  String get productsMinChars =>
      'Введіть щонайменше 2 символи в полі пошуку, щоб знайти продукти в Open Food Facts.';

  @override
  String get protein => 'Білки';

  @override
  String get proteinG => '🥩 Білки (г)';

  @override
  String get proteinsShort => 'білки';

  @override
  String get quantity => 'Кількість';

  @override
  String get quantityUpdated => 'Кількість оновлено';

  @override
  String get quickAdd => 'Додати';

  @override
  String get quickApri => 'Apri';

  @override
  String get quickBarcode => 'Штрихкод';

  @override
  String get quickPhoto => 'Фото';

  @override
  String get recentSearches => 'Недавні пошуки';

  @override
  String recipeMacrosLine(
    String calories,
    String protein,
    String fat,
    String carbs,
  ) {
    return '$calories ккал на порцію · Б $protein г · Ж $fat г · В $carbs г';
  }

  @override
  String get recipeNotFound => 'Рецепт не знайдено';

  @override
  String get recipeTitle => 'Рецепт';

  @override
  String get retry => 'Повторити';

  @override
  String get returnToToday => 'Повернутись до сьогодні';

  @override
  String get saturatedFatG => 'Насичені жири (г)';

  @override
  String get saveDish => 'Зберегти страву';

  @override
  String get saveMeasurements => 'Зберегти виміри';

  @override
  String get saveMeasurementsFailed =>
      'Не вдалося зберегти виміри. Спробуйте ще раз.';

  @override
  String get saveTo => 'Зберегти в';

  @override
  String get saveWorkout => 'Зберегти тренування';

  @override
  String get saved => 'Збережено';

  @override
  String get savedExclamation => 'Збережено!';

  @override
  String get searchEmptyHint =>
      'Почніть з пошуку або оберіть продукт на інших вкладках.';

  @override
  String get searchHint => 'Шукати продукти, страви, рецепти...';

  @override
  String get selectActivity => 'Оберіть активність';

  @override
  String get serving100g => '100 г';

  @override
  String get serving100ml => '100 мл';

  @override
  String get serving10g => '10 г';

  @override
  String get serving150g => '150 г';

  @override
  String get serving200g => '200 г';

  @override
  String get serving250g => '250 г';

  @override
  String get serving250ml => '250 мл';

  @override
  String get serving50g => '50 г';

  @override
  String get serving50ml => '50 мл';

  @override
  String get serving5g => '5 г';

  @override
  String get servingEggLarge70 => 'велике (70 г)';

  @override
  String get servingEggPiece55 => 'штука (55 г)';

  @override
  String get servingGlass200 => 'склянка (200 мл)';

  @override
  String get servingHandful30 => 'жменя (30 г)';

  @override
  String get servingPiece150 => 'штука (150 г)';

  @override
  String get servingPortion100 => 'порція (100 г)';

  @override
  String get servingPortion150 => 'порція (150 г)';

  @override
  String get servingPortion200 => 'порція (200 г)';

  @override
  String get servingPortion50 => 'порція (50 г)';

  @override
  String get servingRecipePortion => 'порція рецепту';

  @override
  String get servingSlice20 => 'скибочка (20 г)';

  @override
  String get servingSlice30 => 'скибочка (30 г)';

  @override
  String get servingSlice50 => 'скибочка (50 г)';

  @override
  String get servingUnitG => 'г';

  @override
  String get servingUnitMl => 'мл';

  @override
  String get servingsCount => 'Кількість порцій:';

  @override
  String get servingsShort => 'порц.';

  @override
  String get sodiumMg => 'Натрій (мг)';

  @override
  String get statisticsTab => 'Статистика';

  @override
  String get sugarG => 'Цукор (г)';

  @override
  String get tabAll => 'Все';

  @override
  String get tabDishes => 'Страви';

  @override
  String get tabProducts => 'Продукти';

  @override
  String get tabRecipes => 'Рецепти';

  @override
  String get tapToUpdate => 'Натисни щоб оновити';

  @override
  String get todayShort => 'Сьог';

  @override
  String get totalDishWeight => 'г — загальна вага страви';

  @override
  String get unitG => 'г';

  @override
  String get unitGram => 'г';

  @override
  String get unitL => 'л';

  @override
  String get unitLabel => 'Одиниця';

  @override
  String get unitMl => 'мл';

  @override
  String get unitPiece => 'штука';

  @override
  String get unitServing => 'порція';

  @override
  String get userNotAuthorized => 'Користувач не авторизований';

  @override
  String get waist => 'Талія';

  @override
  String get waterAdd250 => '+250 мл';

  @override
  String get waterAdd500 => '+500 мл';

  @override
  String get waterChart => 'Вода';

  @override
  String waterProgress(String percent, String ml) {
    return '$percent% цілі · $ml мл';
  }

  @override
  String get waterTitle => 'Вода';

  @override
  String get weekdayFri => 'Пт';

  @override
  String get weekdayMon => 'Пн';

  @override
  String get weekdaySat => 'Сб';

  @override
  String get weekdaySun => 'Нд';

  @override
  String get weekdayThu => 'Чт';

  @override
  String get weekdayTue => 'Вт';

  @override
  String get weekdayWed => 'Ср';

  @override
  String get weight => 'Вага';

  @override
  String get weightExample => 'Наприклад 72.5';

  @override
  String get weightKgTitle => 'Вага, кг';

  @override
  String weightValue(String value) {
    return '$value кг';
  }

  @override
  String yourBmi(String value, String label) {
    return 'Ваш ІМТ: $value — $label';
  }

  @override
  String get barcodeScannerHint => 'Наведи камеру на штрихкод';

  @override
  String get barcodeScannerTitle => 'Сканування штрихкоду';

  @override
  String get createGoalDeadline => 'Дедлайн';

  @override
  String get createGoalDescriptionLabel => 'Опис';

  @override
  String get createGoalNameLabel => 'Назва';

  @override
  String get createGoalSubmit => 'Створити ціль';

  @override
  String get createGoalTargetLabel => 'Цільове значення';

  @override
  String get createGoalTitle => 'Нова ціль';

  @override
  String get createGoalTypeCalories => 'Ккал';

  @override
  String get createGoalTypeCustom => 'Своя';

  @override
  String get createGoalTypeWater => 'Вода';

  @override
  String get createGoalTypeWeight => 'Вага';

  @override
  String get createGoalTypeWorkout => 'Трен';

  @override
  String get createGoalUnitCustom => 'од.';

  @override
  String get createGoalUnitGlasses => 'склянок';

  @override
  String get createGoalUnitKcal => 'ккал';

  @override
  String get createGoalUnitKg => 'кг';

  @override
  String get createGoalUnitLabel => 'Одиниці';

  @override
  String get createGoalUnitTimes => 'разів';

  @override
  String get createGoalValidation => 'Заповніть назву та ціль';

  @override
  String get foodDetailAdd => 'Додати';

  @override
  String get foodDetailAddIngredient => 'Додати інгредієнт';

  @override
  String get foodDetailAddIngredientRequired => 'Додай хоча б один інгредієнт.';

  @override
  String get foodDetailAddToJournal => '✓ Додати до щоденника';

  @override
  String get foodDetailAddedToJournal => 'Додано до щоденника';

  @override
  String get foodDetailAmountLabel => 'Кількість';

  @override
  String get foodDetailCancel => 'Скасувати';

  @override
  String get foodDetailCarbs => '🌾 Вуглеводи';

  @override
  String get foodDetailCheckIngredients =>
      'Перевір назви та грами інгредієнтів.';

  @override
  String get foodDetailChooseMeal => 'Обери прийом їжі';

  @override
  String foodDetailDateTimeFormat(
    String day,
    String month,
    String year,
    String time,
  ) {
    return '$day $month $year · $time';
  }

  @override
  String get foodDetailEdit => 'Редагувати';

  @override
  String get foodDetailEnergyTitle => 'Енергія';

  @override
  String get foodDetailFat => '🧈 Жири';

  @override
  String get foodDetailFavouriteUpdateFailed => 'Не вдалося оновити обране';

  @override
  String foodDetailGramsDialogTitle(String name) {
    return 'Грами: $name';
  }

  @override
  String get foodDetailGramsLabel => 'Грами';

  @override
  String get foodDetailGramsSuffix => 'г';

  @override
  String foodDetailIngredientGrams(String grams) {
    return '$grams г';
  }

  @override
  String get foodDetailIngredientsSaved => 'Інгредієнти збережено!';

  @override
  String get foodDetailIngredientsTitle => 'Інгредієнти';

  @override
  String foodDetailKcalGoal(String goal) {
    return '/ $goal ккал';
  }

  @override
  String foodDetailKcalValue(String value) {
    return '$value ккал';
  }

  @override
  String get foodDetailMealBreakfast => 'Сніданок';

  @override
  String get foodDetailMealChosenAfterAdd =>
      'Прийом їжі обирається після натискання «Додати до щоденника».';

  @override
  String get foodDetailMealDinner => 'Вечеря';

  @override
  String get foodDetailMealLunch => 'Обід';

  @override
  String get foodDetailMealSnack => 'Перекус';

  @override
  String get foodDetailNoIngredientsYet =>
      'Поки немає інгредієнтів. Натисни «Редагувати», щоб додати.';

  @override
  String get foodDetailNoMacroData => 'Немає даних БЖВ для діаграми';

  @override
  String get foodDetailNutrientsTitle => 'Поживні речовини';

  @override
  String get foodDetailProtein => '🥩 Білки';

  @override
  String get foodDetailSave => 'Зберегти';

  @override
  String get foodDetailSourceApriCreated => 'Створено в Apri';

  @override
  String get foodDetailSourceCustom => 'Моя страва';

  @override
  String get foodDetailSourceLocal => 'Локальна база';

  @override
  String get foodDetailSourceManual => 'Вручну';

  @override
  String get foodDetailSourceRecipe => 'Рецепт ApriGoal';

  @override
  String get geminiErrorGeneric => 'Щось пішло не так. Спробуй ще раз.';

  @override
  String get geminiErrorNoNetwork => 'Немає підключення до інтернету.';

  @override
  String get geminiErrorRateLimit =>
      'Забагато запитів. Зачекай хвилину і спробуй ще раз.';

  @override
  String get goalsDelete => 'Видалити';

  @override
  String get goalsEmptyActive => 'Додайте першу ціль (+)';

  @override
  String get goalsEmptyCompleted => 'Немає виконаних';

  @override
  String goalsErrorPrefix(String error) {
    return 'Помилка: $error';
  }

  @override
  String get goalsMarkDone => 'Виконано';

  @override
  String goalsProgress(String current, String target, String unit) {
    return '$current / $target $unit';
  }

  @override
  String get goalsScreenTitle => 'SMART-цілі';

  @override
  String get goalsTabActive => 'Активні';

  @override
  String get goalsTabCompleted => 'Виконані';

  @override
  String get monthApril => 'квітня';

  @override
  String get monthAugust => 'серпня';

  @override
  String get monthDecember => 'грудня';

  @override
  String get monthFebruary => 'лютого';

  @override
  String get monthJanuary => 'січня';

  @override
  String get monthJuly => 'липня';

  @override
  String get monthJune => 'червня';

  @override
  String get monthMarch => 'березня';

  @override
  String get monthMay => 'травня';

  @override
  String get monthNovember => 'листопада';

  @override
  String get monthOctober => 'жовтня';

  @override
  String get monthSeptember => 'вересня';

  @override
  String get notificationChannelWater => 'Вода';

  @override
  String get notificationChannelWaterDesc => 'Нагадування пити воду';

  @override
  String get notificationChannelWeight => 'Вага';

  @override
  String get notificationChannelWeightDesc => 'Щотижневе зважування';

  @override
  String get notificationChannelWorkout => 'Тренування';

  @override
  String get notificationChannelWorkoutDesc => 'Нагадування про тренування';

  @override
  String get notificationTestBody =>
      'Якщо бачиш це — локальні сповіщення працюють! 🎉';

  @override
  String get notificationTestTitle => 'Тест Aprigoal';

  @override
  String get notificationWaterBody => 'Не забудь попити води 💧';

  @override
  String get notificationWaterTitle => 'Час води';

  @override
  String get notificationWeightBody => 'Час зважитись ⚖️';

  @override
  String get notificationWeightTitle => 'Вага';

  @override
  String get notificationWorkoutBody => 'Час розім\'ятись 🏋️';

  @override
  String get notificationWorkoutTitle => 'Тренування';

  @override
  String notificationsDailyAt(String time) {
    return 'Щодня $time';
  }

  @override
  String get notificationsTestButton => 'Тест сповіщення';

  @override
  String get notificationsTestSent => 'Надіслано!';

  @override
  String get notificationsWaterReminder => 'Нагадування про воду';

  @override
  String get notificationsWaterTime => 'Час води';

  @override
  String get notificationsWeightMonday => 'Зважування щопонеділка 09:00';

  @override
  String get notificationsWorkoutReminder => 'Нагадування про тренування';

  @override
  String get notificationsWorkoutTime => 'Час тренувань';

  @override
  String get profileActivityHighSubtitle =>
      'Інтенсивні тренування 6–7 разів на тиждень.';

  @override
  String get profileActivityHighTitle => 'Активний';

  @override
  String get profileActivityLightSubtitle =>
      'Прогулянки, легкі тренування 1–3 рази на тиждень.';

  @override
  String get profileActivityLightTitle => 'Легкий';

  @override
  String get profileActivityModerateSubtitle =>
      'Тренування 3–5 разів на тиждень.';

  @override
  String get profileActivityModerateTitle => 'Помірний';

  @override
  String get profileActivitySedentarySubtitle =>
      'Офіс, тренувань мало або немає.';

  @override
  String get profileActivitySedentaryTitle => 'Сидячий';

  @override
  String get profileActivityVeryHighSubtitle =>
      'Двічі на день або фізична робота.';

  @override
  String get profileActivityVeryHighTitle => 'Спортивний';

  @override
  String get profileCustomKcalLabel => 'Добова норма калорій, ккал';

  @override
  String get profileCustomKcalValidation =>
      'Вкажіть добову норму калорій (800–8000)';

  @override
  String get profileCustomSave => 'Зберегти';

  @override
  String get profileCustomSaved => 'Збережено';

  @override
  String get profileCustomSettingsTitle => 'Власні налаштування';

  @override
  String get profileCustomWaterHelper => 'Наприклад 2000 мл';

  @override
  String get profileCustomWaterLabel => 'Норма води, мл на день';

  @override
  String get profileCustomWaterValidation => 'Норма води: 500–6000 мл';

  @override
  String get profileEditEmailHelper => 'Зміна email незабаром у застосунку';

  @override
  String get profileEditEmailLabel => 'Email';

  @override
  String get profileEditNameLabel => 'Ім\'я';

  @override
  String get profileEditSave => 'Зберегти';

  @override
  String get profileEditSaved => 'Збережено';

  @override
  String get profileEditTitle => 'Профіль';

  @override
  String get profileGoalsActivityLevel => 'Рівень активності';

  @override
  String get profileGoalsBirthDate => 'Дата народження';

  @override
  String get profileGoalsCurrentWeight => 'Поточна вага';

  @override
  String get profileGoalsCurrentWeightDialog => 'Поточна вага (кг)';

  @override
  String profileGoalsEstimatedNorm(String kcal) {
    return 'Орієнтовна норма зараз: $kcal ккал';
  }

  @override
  String get profileGoalsFemale => 'Жіноча';

  @override
  String get profileGoalsGainWeight => 'Набрати вагу';

  @override
  String get profileGoalsGender => 'Стать';

  @override
  String get profileGoalsHeight => 'Зріст';

  @override
  String get profileGoalsHeightDialog => 'Зріст (см)';

  @override
  String profileGoalsHeightValue(String value) {
    return '$value см';
  }

  @override
  String get profileGoalsHeightWeight => 'Зріст і вага';

  @override
  String get profileGoalsLoseWeight => 'Схуднути';

  @override
  String get profileGoalsMainGoal => 'Основна ціль';

  @override
  String get profileGoalsMaintain => 'Утримати вагу';

  @override
  String get profileGoalsMale => 'Чоловіча';

  @override
  String get profileGoalsPickDate => 'Оберіть дату';

  @override
  String get profileGoalsPreferNotSay => 'Не хочу казати';

  @override
  String get profileGoalsSave => 'Зберегти';

  @override
  String profileGoalsSavedNorm(String kcal) {
    return 'Збережено. Нова норма: $kcal ккал/день';
  }

  @override
  String get profileGoalsTargetWeight => 'Цільова вага';

  @override
  String get profileGoalsTargetWeightDialog => 'Цільова вага (кг)';

  @override
  String get profileGoalsTitle => 'Ціль і параметри';

  @override
  String profileGoalsWeightValue(String value) {
    return '$value кг';
  }

  @override
  String get profileNotificationsTitle => 'Поради та сповіщення';

  @override
  String get recipesCatalogBakedSalmon => 'Лосось запечений';

  @override
  String get recipesCatalogBorscht => 'Борщ український';

  @override
  String get recipesCatalogBuckwheatVeg => 'Гречка з овочами';

  @override
  String get recipesCatalogCaesarSalad => 'Салат Цезар';

  @override
  String get recipesCatalogCheeseVarenyky => 'Вареники з сиром';

  @override
  String get recipesCatalogChickenBulgur => 'Куряча грудка з булгуром';

  @override
  String get recipesCatalogGrilledChicken => 'Куряча грудка гриль';

  @override
  String recipesCatalogKcalTime(String kcal, String time) {
    return '$kcal ккал · $time';
  }

  @override
  String get recipesCatalogOatmealBerries => 'Вівсянка з ягодами';

  @override
  String get recipesCatalogSyrniki => 'Сирники з йогуртом';

  @override
  String get recipesCatalogVeggieOmelet => 'Омлет з овочами';

  @override
  String get recipesComingSoon => 'Рецепт буде доступний незабаром';

  @override
  String get recipesFavourites => 'Улюблені';

  @override
  String get recipesFilterAll => 'Все';

  @override
  String get recipesFilterDishes => 'Страви';

  @override
  String get recipesFilterMine => 'Мої';

  @override
  String get recipesFilterProducts => 'Продукти';

  @override
  String get recipesFrequentSearches => 'Найчастіші запити';

  @override
  String get recipesNothingFound => 'Нічого не знайдено';

  @override
  String get recipesRecentSearches => 'Недавні пошуки';

  @override
  String get recipesScreenTitle => 'Харчування';

  @override
  String get recipesSearchHint => 'Шукати продукти, страви...';

  @override
  String get recipesTabMyDishes => 'Мої страви';

  @override
  String get recipesTabRecipes => 'Рецепти';

  @override
  String get visionAddFoodButton => '+ Додати';

  @override
  String get visionAddFoodFailedGeneric =>
      'Не вдалося записати страву — уточни назву та калорії.';

  @override
  String visionAddFoodFailedNamed(String food) {
    return 'Не знайшов «$food» і немає коректних даних для запису. Спробуй «Рецепти» або додай калорії.';
  }

  @override
  String get visionAskGramsDefault =>
      'Напиши, будь ласка, скільки грам або порцій — число або «тарілка», «порція», «склянка».';

  @override
  String visionAskGramsFood(String food) {
    return 'Скільки грам «$food» ти зʼїв? Можна просто число.';
  }

  @override
  String get visionAskGramsGeneric =>
      'Скільки грам або якої порції? Напиши число або «тарілка», «порція».';

  @override
  String visionAskGramsQuestion(String food) {
    return 'Скільки грам $food ти зʼїв?';
  }

  @override
  String get visionCamera => 'Камера';

  @override
  String get visionClipboardEmpty => '(Повідомлення без тексту)';

  @override
  String get visionClipboardPhoto => '(Фото)';

  @override
  String get visionClose => 'Закрити';

  @override
  String get visionConfirmCancelled => 'Добре, не записую.';

  @override
  String get visionCopied => 'Скопійовано';

  @override
  String get visionCopy => 'Копіювати';

  @override
  String get visionCopyMealFailed =>
      'Не вдалося скопіювати прийом їжі. Перевір дати та назву прийому.';

  @override
  String visionCopyMealRange(
    String meal,
    String sourceDate,
    String days,
    String fromDate,
    String toDate,
    String perDay,
    String mode,
  ) {
    return 'Скопіював $meal з $sourceDate на $days днів ($fromDate — $toDate, $perDay поз./день, $mode).';
  }

  @override
  String visionCopyMealSingle(
    String verb,
    String meal,
    String sourceDate,
    String targetDate,
    String count,
    String countLabel,
  ) {
    return '$verb $meal з $sourceDate на $targetDate ($count $countLabel).';
  }

  @override
  String visionCopyMealSourceEmpty(String meal, String date) {
    return 'У $meal за $date немає записів — нічого копіювати.';
  }

  @override
  String get visionCopyModeAppend => 'додавання';

  @override
  String get visionCopyModeReplace => 'заміна';

  @override
  String get visionCopyVerbAppend => 'Додав';

  @override
  String get visionCopyVerbReplace => 'Поставив';

  @override
  String get visionCreateDishFailed =>
      'Не вдалося створити страву — перевір інгредієнти та грамовки.';

  @override
  String get visionCreateDishNeedIngredients =>
      'Потрібні назва страви та інгредієнти з грамами.';

  @override
  String get visionDefaultDishName => 'Страва';

  @override
  String get visionDefaultFoodName => 'цієї їжі';

  @override
  String get visionDefaultPhotoFoodName => 'Страва з фото';

  @override
  String get visionDisclaimer =>
      'Apri — AI-асистент. Може помилятися. Поради не замінюють консультацію лікаря.';

  @override
  String get visionDishCreatedGeneric => 'Страву створено!';

  @override
  String visionDishCreatedNamed(String name) {
    return 'Страву «$name» створено!';
  }

  @override
  String get visionDishSavedGeneric => 'Страву збережено в «Мої страви».';

  @override
  String visionDishSavedNamed(String name) {
    return 'Страву «$name» збережено в «Мої страви».';
  }

  @override
  String get visionEdit => 'Редагувати';

  @override
  String get visionErrorBadDate =>
      'Не вдалося розпізнати дату. Напиши ДД.ММ.РРРР або «сьогодні» / «вчора».';

  @override
  String get visionErrorBadOffset => 'Некоректне зміщення днів.';

  @override
  String get visionErrorDuringRecord =>
      'Помилка під час запису. Спробуй ще раз.';

  @override
  String get visionErrorEmptyModelResponse => 'Порожня відповідь від моделі';

  @override
  String get visionErrorFutureDate =>
      'Дата не може бути в майбутньому. Обери сьогодні, вчора або минулу дату.';

  @override
  String get visionErrorMissingApiKey =>
      'Додайте GEMINI_API_KEY через --dart-define=GEMINI_API_KEY=...';

  @override
  String get visionErrorNoMetrics =>
      'Немає жодного параметра для збереження. Додай хоча б одне число.';

  @override
  String get visionErrorNotAuthorized => 'Користувач не авторизований';

  @override
  String visionErrorRecordFoodNamed(String food) {
    return 'Не зміг записати «$food» з такими даними. Перевір базу або калорії.';
  }

  @override
  String get visionErrorRecordGeneric =>
      'Не вдалося записати — уточни назву або додай страву в «Рецепти».';

  @override
  String get visionErrorSaveDataFailed =>
      'Не вдалося зберегти дані. Спробуй ще раз.';

  @override
  String get visionErrorUnsupportedFunction => 'Функція не підтримується.';

  @override
  String visionFoodAddedToJournal(String name) {
    return '$name додано до щоденника!';
  }

  @override
  String get visionFoodNotFoundGeneric =>
      'Не зміг знайти цю страву. Додай її вручну або через «Рецепти».';

  @override
  String visionFoodNotFoundNamed(String food) {
    return 'Не знайшов «$food» у твоїх стравах і базі. Спробуй уточнити назву або «Рецепти».';
  }

  @override
  String get visionGallery => 'Галерея';

  @override
  String visionGramsValue(String value) {
    return '$value г';
  }

  @override
  String get visionHeaderSubtitle => 'AI асистент';

  @override
  String get visionImageCuePhoto => 'фото';

  @override
  String get visionInputHint => 'Написати Apri...';

  @override
  String visionKcalValue(String value) {
    return '$value ккал';
  }

  @override
  String visionMealGramsLine(String meal, String grams) {
    return '$meal  •  $grams г';
  }

  @override
  String get visionMeasurementLabelBiceps => 'обхват біцепса';

  @override
  String get visionMeasurementLabelCalf => 'обхват гомілки';

  @override
  String get visionMeasurementLabelChest => 'обхват грудей';

  @override
  String get visionMeasurementLabelGeneric => 'вимір';

  @override
  String get visionMeasurementLabelHips => 'обхват стегон';

  @override
  String get visionMeasurementLabelNeck => 'обхват шиї';

  @override
  String get visionMeasurementLabelWaist => 'обхват талії';

  @override
  String get visionMeasurementLabelWeight => 'вагу';

  @override
  String get visionMeasurementSaveFailed => 'Не вдалося зберегти вимір.';

  @override
  String visionMeasurementSavedLabel(String label, String value, String unit) {
    return 'Збережено $label: $value$unit';
  }

  @override
  String visionMeasurementsSaved(String date, String details) {
    return '✓ Збережено на $date: $details.';
  }

  @override
  String visionMetricBiceps(String value) {
    return 'біцепс $value см';
  }

  @override
  String visionMetricCalf(String value) {
    return 'гомілка $value см';
  }

  @override
  String visionMetricChest(String value) {
    return 'груди $value см';
  }

  @override
  String visionMetricHips(String value) {
    return 'стегна $value см';
  }

  @override
  String visionMetricNeck(String value) {
    return 'шия $value см';
  }

  @override
  String visionMetricWaist(String value) {
    return 'талія $value см';
  }

  @override
  String visionMetricWeight(String value) {
    return 'вага $value кг';
  }

  @override
  String get visionNo => 'Ні';

  @override
  String get visionNoPendingConfirmation => 'Немає очікуваного підтвердження.';

  @override
  String get visionPhotoAnalysisTitle => 'Аналіз фото';

  @override
  String visionPhotoFoodMacrosLine(String grams, String calories) {
    return '~$grams г  •  $calories ккал';
  }

  @override
  String get visionPosPerDay => 'поз./день';

  @override
  String get visionPositionSingular => 'позиція';

  @override
  String get visionPositionsPlural => 'позицій';

  @override
  String get visionQuickChipAnalyzeDay => 'Проаналізуй мій день';

  @override
  String get visionQuickChipAteEggBreakfast => 'З\'їв яєчню на сніданок';

  @override
  String get visionQuickChipCopyYesterdayBreakfast =>
      'Скопіюй вчорашній сніданок';

  @override
  String get visionQuickChipLunchSuggestion => 'Що з\'їсти на обід?';

  @override
  String get visionQuickChipWeighedMorning => 'Вранці зважився';

  @override
  String get visionRecordToJournal => 'Записати в щоденник';

  @override
  String visionRecordedFoodEnjoy(String food, String meal) {
    return 'Записав «$food» до $meal — смачного!';
  }

  @override
  String visionRecordedFoodGrams(String food, String meal, String grams) {
    return 'Записав «$food» до $meal — $grams г.';
  }

  @override
  String get visionRecordedToJournal => 'Записав у щоденник.';

  @override
  String get visionSaveFailedShort => 'Не вдалося зберегти.';

  @override
  String get visionSavedShort => '✓ Збережено.';

  @override
  String get visionSavedToJournal => '✅ Записано в щоденник!';

  @override
  String get visionSavedToMyDishes => 'Збережено в «Мої страви»';

  @override
  String get visionSettingsSoon => 'Налаштування — незабаром';

  @override
  String get visionSpeakNow => 'Говоріть…';

  @override
  String get visionSpeechUnavailable => 'Розпізнавання мови недоступне';

  @override
  String visionTodayStats(
    String calories,
    String target,
    String left,
    String protein,
    String fat,
    String carbs,
  ) {
    return 'Ось статистика на сьогодні: $calories ккал із приблизно $target ккал (залишилось близько $left ккал). Білки ~$protein г, жири ~$fat г, вуглеводи ~$carbs г.';
  }

  @override
  String get visionTypingAnalyzingDiet => 'Apri аналізує твій раціон...';

  @override
  String get visionTypingCountingCalories => 'Apri рахує калорії...';

  @override
  String get visionTypingDefault => 'Apri пише відповідь...';

  @override
  String get visionTypingRecordingJournal => 'Apri записує в щоденник...';

  @override
  String get visionTypingSearchingRecipes => 'Apri шукає рецепти...';

  @override
  String get visionUnknownConfirmationType => 'Невідомий тип підтвердження.';

  @override
  String get visionWelcomeMessage =>
      'Привіт! Я Apri — допомагаю з харчуванням і щоденником. Розкажи що їв сьогодні або запитай про калорії та вагу.\n\nНагадую: я можу помилятися; рішення про здоров\'я — з лікарем.';

  @override
  String get visionYes => 'Так';

  @override
  String get searchMyDishesHint => 'Шукати мої страви';

  @override
  String get createDishTooltip => 'Створити страву';

  @override
  String loadErrorWithDetail(String error) {
    return 'Помилка завантаження: $error';
  }

  @override
  String get loadErrorCheckInternet =>
      'Помилка завантаження. Перевірте інтернет.';

  @override
  String get noDishesYet => 'Ще немає страв';

  @override
  String get createFirstDishHint => 'Створіть першу страву\nабо попросіть Apri';

  @override
  String get pickIngredientTitle => 'Оберіть інгредієнт';

  @override
  String get searchTitle => 'Пошук';

  @override
  String get googleSignInCancelled => 'Скасовано користувачем';

  @override
  String copyTooManyDays(String max) {
    return 'Занадто багато днів для копіювання (макс. $max)';
  }

  @override
  String get noCalorieData => 'Немає даних про калорії';

  @override
  String kcalPer100gManual(String kcal) {
    return '$kcal ккал / 100 г · вручну';
  }

  @override
  String kcalPer100gLocal(String kcal) {
    return '$kcal ккал / 100 г · локально';
  }

  @override
  String get oneServing => '1 порція';
}
