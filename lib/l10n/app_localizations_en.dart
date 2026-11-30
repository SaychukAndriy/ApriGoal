// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navJournal => 'Journal';

  @override
  String get navProgress => 'Progress';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navProfile => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get messagesCard => 'Messages';

  @override
  String get tipsCard => 'Tips';

  @override
  String get supportServiceFullWidth => 'ℹ️ Help & support';

  @override
  String get supportDialogTitle => 'Help & support';

  @override
  String get supportDialogBody =>
      'Contact support via email in the app or on the website. We reply within one business day.';

  @override
  String get ok => 'OK';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get sectionAccount => 'Account';

  @override
  String get tileProfileTitle => 'Profile';

  @override
  String get tileProfileSubtitle => 'Email, password, info…';

  @override
  String get tileGoalsTitle => 'Goal & metrics';

  @override
  String get tileGoalsSubtitle => 'Sex, birth year, goal, target weight';

  @override
  String get tileNotificationsTitle => 'Tips & notifications';

  @override
  String get tileNotificationsSubtitle => 'Meal tips, reminders';

  @override
  String get tileCustomSettingsTitle => 'Custom settings';

  @override
  String get tileCustomSettingsSubtitle => 'Daily calories, hydration…';

  @override
  String get tileAppTitle => 'App';

  @override
  String get tileAppSubtitle => 'Appearance & language';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete account?';

  @override
  String get deleteAccountConfirmBody =>
      'All profile data will be removed. This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccountFailedPrefix => 'Could not delete account:';

  @override
  String get deleteAccountFailedSuffix =>
      'Try signing out and back in if much time has passed since login.';

  @override
  String get inboxTitle => 'Messages';

  @override
  String get inboxPlaceholder => 'Messages from ApriGoal will appear here.';

  @override
  String get tipsTitle => 'Tips';

  @override
  String get tipsPlaceholder =>
      'Short nutrition and movement tips will appear here.';

  @override
  String get appAppearanceTitle => 'App';

  @override
  String get languageSectionTitle => 'Interface language';

  @override
  String get languageUkrainian => 'Ukrainian';

  @override
  String get languageEnglish => 'English';

  @override
  String get accountDisabled => 'This account has been disabled.';

  @override
  String get activityHighSubtitle => 'Intense workouts 6–7 times per week.';

  @override
  String get activityHighTitle => 'Active';

  @override
  String get activityLightSubtitle =>
      'Walks, light workouts 1–3 times per week.';

  @override
  String get activityLightTitle => 'Light';

  @override
  String get activityModerateSubtitle => 'Workouts 3–5 times per week.';

  @override
  String get activityModerateTitle => 'Moderate';

  @override
  String get activitySedentarySubtitle => 'Desk job, little or no exercise.';

  @override
  String get activitySedentaryTitle => 'Sedentary';

  @override
  String get activityStepSubtitle =>
      'On average — we\'ll account for occasional spikes later.';

  @override
  String get activityStepTitle => 'What does a typical week look like?';

  @override
  String get activityVeryHighSubtitle =>
      'Twice daily or physically demanding work.';

  @override
  String get activityVeryHighTitle => 'Athletic';

  @override
  String get alreadyRegistered => 'Already registered? ';

  @override
  String apriIntroHeader(String current, String total) {
    return 'MEET APRI · $current / $total';
  }

  @override
  String get apriIntroSlide1Body =>
      'Tell Apri what you ate. It will find the item, confirm grams, and log it to the right meal — on the day currently open in your journal.';

  @override
  String get apriIntroSlide1Example1 =>
      'had two slices of avocado toast and an espresso';

  @override
  String get apriIntroSlide1Example2 => 'copy yesterday\'s lunch to today';

  @override
  String get apriIntroSlide1Title => 'Voice or text — write like a human';

  @override
  String get apriIntroSlide2Body =>
      'Apri scans barcodes automatically. For a plate or label, tap the capture button.';

  @override
  String get apriIntroSlide2Example1 => 'chocolate bar barcode';

  @override
  String get apriIntroSlide2Example2 => 'photo of a bowl of borscht';

  @override
  String get apriIntroSlide2Example3 => 'photo of a yogurt label';

  @override
  String get apriIntroSlide2Title => 'Camera — plate, label, or barcode';

  @override
  String get apriIntroSlide3Body =>
      'Apri can save your borscht recipe, add a glass of water, or log your morning weight — just say or type it.';

  @override
  String get apriIntroSlide3Example1 =>
      'create a borscht recipe: 500 g beetroot, 300 g cabbage…';

  @override
  String get apriIntroSlide3Example2 => 'a glass of water';

  @override
  String get apriIntroSlide3Example3 => 'weighed myself this morning — 65.3 kg';

  @override
  String get apriIntroSlide3Title =>
      'Not just food — recipes, water, measurements';

  @override
  String get apriIntroSlide4Body =>
      'If you recently logged \"pork borscht\" 250 g, next time just type \"borscht\" — Apri will use the same entry.';

  @override
  String get apriIntroSlide4Example1 => 'oatmeal';

  @override
  String get apriIntroSlide4Example2 => 'borscht again';

  @override
  String get apriIntroSlide4Title => 'Journal memory — knows your habits';

  @override
  String get apriIntroSlide5Badge => '⭐ PREMIUM';

  @override
  String get apriIntroSlide5Body =>
      'Beyond protein, fat, and carbs, fiber, sugars, sodium, and saturated fat are tracked too.';

  @override
  String get apriIntroSlide5Example1 => 'how much fiber is in borscht?';

  @override
  String get apriIntroSlide5Example2 => 'sugars in my breakfast';

  @override
  String get apriIntroSlide5Title =>
      'Not just calories — fiber, sugars, sodium';

  @override
  String get apriIntroSlide6Badge => '👑 MAX';

  @override
  String get apriIntroSlide6Body =>
      'Tell Apri about allergies, diet, or health conditions — it remembers across sessions and adapts its advice.';

  @override
  String get apriIntroSlide6Example1 => 'remember, I\'m vegetarian';

  @override
  String get apriIntroSlide6Example2 => 'remember, I\'m allergic to peanuts';

  @override
  String get apriIntroSlide6Title => 'Persistent memory';

  @override
  String get apriIntroSlide7Body =>
      'Start with anything — log your first meal or just say hello.';

  @override
  String get apriIntroSlide7Title => 'You\'re set! Apri is waiting for you.';

  @override
  String authErrorWithCode(String code) {
    return 'Authentication error ($code)';
  }

  @override
  String get back => 'Back';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get begin => 'Get started';

  @override
  String get birthDateStepSubtitle =>
      'Needed for a more accurate metabolism estimate.';

  @override
  String get birthDateStepTitle => 'Date of birth';

  @override
  String bmrTdeeLine(String bmr, String tdee) {
    return 'BMR: $bmr kcal · TDEE ≈ $tdee kcal';
  }

  @override
  String get calculatingSubtitle => 'Calculating BMR and daily target';

  @override
  String get calculatingTitle => 'Building your plan';

  @override
  String get changePasswordFailedRetry =>
      'Could not change password. Please try again.';

  @override
  String changePasswordFailedWithCode(String code) {
    return 'Could not change password ($code)';
  }

  @override
  String get currentWeightDialogTitle => 'Current weight (kg)';

  @override
  String get dailyTargetLabel => 'DAILY TARGET';

  @override
  String get datePlaceholder => 'dd.mm.yyyy';

  @override
  String get done => 'Done';

  @override
  String get emailAlreadyInUse => 'This email is already registered.';

  @override
  String get emailNotVerifiedYet =>
      'Email not verified yet. Check your inbox and try again.';

  @override
  String emailSentBody(String email) {
    return 'Check $email\nand follow the link';
  }

  @override
  String get emailSentTitle => 'Email sent!';

  @override
  String get enterEmail => 'Enter your email.';

  @override
  String get enterName => 'Enter your name.';

  @override
  String get enterValidEmail => 'Enter a valid email address.';

  @override
  String get expiredActionCode => 'This link has expired. Request a new email.';

  @override
  String get forgotPasswordLink => 'Forgot?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we\'ll send a reset link';

  @override
  String get forgotPasswordTitle => 'Forgot password?';

  @override
  String fromWeight(String weight) {
    return 'from $weight kg';
  }

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderStepTitle => 'Sex';

  @override
  String genericErrorWithCode(String code) {
    return 'Error ($code)';
  }

  @override
  String get goToJournal => 'Go to journal';

  @override
  String get goalGainSubtitle => 'A controlled surplus for recomposition.';

  @override
  String get goalGainTitle => 'Gain weight';

  @override
  String get goalLoseSubtitle =>
      'A moderate deficit. Steady progress without burnout.';

  @override
  String get goalLoseTitle => 'Lose weight';

  @override
  String get goalMaintainSubtitle =>
      'Eat at maintenance. Track to stay on top of things.';

  @override
  String get goalMaintainTitle => 'Maintain weight';

  @override
  String get goalStepTitle => 'What is your main goal?';

  @override
  String get heightDialogTitle => 'Height (cm)';

  @override
  String get heightWeightStepSubtitle =>
      'Enter your numbers. You\'ll track weight changes in the journal.';

  @override
  String get heightWeightStepTitle => 'Height and current weight';

  @override
  String get iVerified => 'I\'ve verified';

  @override
  String get invalidActionCode => 'Invalid or already used link.';

  @override
  String get invalidCredential => 'Invalid credentials.';

  @override
  String get invalidEmailFormat => 'Invalid email format.';

  @override
  String get invalidResetLink => 'Invalid password reset link.';

  @override
  String get labelConfirmPassword => 'CONFIRM PASSWORD';

  @override
  String get labelCurrentWeight => 'CURRENT WEIGHT';

  @override
  String get labelEmail => 'EMAIL';

  @override
  String get labelHeight => 'HEIGHT';

  @override
  String get labelName => 'NAME';

  @override
  String get labelNewPassword => 'NEW PASSWORD';

  @override
  String get labelPassword => 'PASSWORD';

  @override
  String get landingBenefit1Subtitle =>
      'Numbers from physiology, not fitness folklore.';

  @override
  String get landingBenefit1Title => 'Science-based';

  @override
  String get landingBenefit2Subtitle =>
      'Log food by text — Apri handles the rest.';

  @override
  String get landingBenefit2Title => 'Apri — your AI assistant';

  @override
  String get landingBenefit3Subtitle =>
      'Lose, maintain, or gain — change your goal whenever you need.';

  @override
  String get landingBenefit3Title => 'Your pace';

  @override
  String get landingFooter =>
      'About 2 minutes · any step can be skipped · everything can be changed later';

  @override
  String get landingRibbon => 'TWO MINUTES · NOTHING EXTRA';

  @override
  String get landingTagline =>
      'An AI companion that opens your path to health.\nWe\'ll tailor it to you.';

  @override
  String get landingWelcomePrefix => 'Welcome to';

  @override
  String get loginSubtitle => 'Let\'s pick up where you left off.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get macroCarbs => 'CARB';

  @override
  String get macroFat => 'FAT';

  @override
  String macroGrams(String grams) {
    return '${grams}g';
  }

  @override
  String get macroProtein => 'PRO';

  @override
  String get meetApri => 'Meet Apri →';

  @override
  String get nameMinLength => 'Name must be at least 2 characters.';

  @override
  String get nameTooLong => 'Name is too long.';

  @override
  String get newPasswordSubtitle => 'Create a new password for your account';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get next => 'Next ›';

  @override
  String get nextShort => 'Next';

  @override
  String get noAccount => 'No account? ';

  @override
  String get noArguments => 'Missing arguments';

  @override
  String get noProductData => 'No product data';

  @override
  String get operationNotAllowed =>
      'This sign-in method is disabled in the Firebase console.';

  @override
  String get orDivider => 'OR';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters.';

  @override
  String get passwordResetSuccess => 'Password updated successfully';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get recommendedOption => 'Recommended option';

  @override
  String get refreshStatusFailed =>
      'Could not refresh status. Please try again.';

  @override
  String get registerSubtitle => 'One minute and your journal is ready.';

  @override
  String get registerTitle => 'Let\'s get started';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get resend => 'Send again';

  @override
  String resendWithCooldown(String seconds) {
    return 'Send again (${seconds}s)';
  }

  @override
  String get resultEyebrow => '+ YOUR NUMBERS';

  @override
  String get resultFooter =>
      'These are starting numbers. We\'ll adjust them after the first week — based on feedback and your journal.';

  @override
  String get resultGoalGainSubtitle =>
      'We\'ll add a balanced energy surplus for gaining.';

  @override
  String get resultGoalLoseSubtitle =>
      'We\'ll build your day around a gentle calorie deficit — without harsh restrictions.';

  @override
  String get resultGoalMaintainSubtitle =>
      'We\'ll maintain your current weight with a clear daily guide.';

  @override
  String get resultTitle => 'Here\'s your daily plan.';

  @override
  String get save => 'Save';

  @override
  String get send => 'Send';

  @override
  String get sendEmailFailedRetry => 'Could not send email. Please try again.';

  @override
  String sendEmailFailedWithCode(String code) {
    return 'Could not send email ($code)';
  }

  @override
  String get sendVerificationFailed => 'Could not send email. Try again later.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signUp => 'Sign up';

  @override
  String get targetWeightDialogTitle => 'Target weight (kg)';

  @override
  String get targetWeightStepSubtitle => 'Target weight. Realistic beats fast.';

  @override
  String get targetWeightStepTitle => 'What weight are you aiming for?';

  @override
  String get timeoutExceeded => 'Request timed out';

  @override
  String get tooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get unitCm => 'cm';

  @override
  String get unitKcal => ' kcal';

  @override
  String get unitKg => 'kg';

  @override
  String unknownError(String error) {
    return 'Unknown error: $error';
  }

  @override
  String get userNotFound => 'No user found with this email.';

  @override
  String get verificationEmailResent => 'Verification email sent again.';

  @override
  String get verifyEmailBodyNoEmail =>
      'We sent an email to your inbox. Open the link in the email, then tap \"I\'ve verified\".';

  @override
  String verifyEmailBodyWithEmail(String email) {
    return 'We sent an email to $email. Open the link in the email, then tap \"I\'ve verified\".';
  }

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get weakPassword => 'Password is too weak (min. 6 characters).';

  @override
  String weightDiffNegative(String diff) {
    return '$diff kg';
  }

  @override
  String weightDiffPositive(String diff) {
    return '+$diff kg';
  }

  @override
  String get weightHintExample => 'e.g. 71.5';

  @override
  String get wrongPassword => 'Incorrect password.';

  @override
  String get activityCycling => 'Cycling';

  @override
  String activityKcalEstimate(String kcal) {
    return '~$kcal kcal';
  }

  @override
  String get activityRunning => 'Running';

  @override
  String get activitySectionHint =>
      'Choose an activity type and save your burn estimate.';

  @override
  String get activityStrength => 'Strength';

  @override
  String get activitySwimming => 'Swimming';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityWalking => 'Walking';

  @override
  String get activityYoga => 'Yoga';

  @override
  String get add => 'Add';

  @override
  String get addIngredientsHint => 'Add ingredients';

  @override
  String get addMeasurementRecords => 'Add measurement records';

  @override
  String get addMoreDaysForTrend =>
      'Add measurements on another day to see trends';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get addToDiaryTitle => 'Add to diary';

  @override
  String addToMeal(String meal) {
    return 'Add to $meal';
  }

  @override
  String get addTooltip => 'Add';

  @override
  String get addWaterTitle => 'Add water';

  @override
  String get addedToDiary => 'Added to diary';

  @override
  String get badge7DayStreak => '7-day streak';

  @override
  String get badgeDone => 'Completed';

  @override
  String get badgeFirstEntry => 'First entry';

  @override
  String get badgeFirstKilogram => 'First kilogram';

  @override
  String get badgeInProgress => 'In progress';

  @override
  String get badgeLocked => 'Locked';

  @override
  String get badgeWaterBalance => 'Water balance';

  @override
  String get badgesTab => 'Badges';

  @override
  String get barcodeProductNotFound =>
      'Product not found. Try entering it manually.';

  @override
  String get barcodeTooltip => 'Barcode';

  @override
  String get biceps => 'Biceps';

  @override
  String get bmi => 'BMI';

  @override
  String get bmiDialogTitle => 'Body mass index (BMI)';

  @override
  String get bmiFormula => 'BMI = weight (kg) / height² (m)';

  @override
  String get bmiNormal => 'Normal';

  @override
  String get bmiObese => 'Obesity';

  @override
  String get bmiOverweight => 'Overweight';

  @override
  String bmiRangeRow(String range, String label) {
    return '$range — $label';
  }

  @override
  String get bmiUnderweight => 'Underweight';

  @override
  String get bodyMeasurements => 'Body measurements';

  @override
  String get calf => 'Calf';

  @override
  String get calories => 'Calories';

  @override
  String get caloriesChart => 'Calories';

  @override
  String get caloriesKcal => '🔥 Calories (kcal)';

  @override
  String get carbs => 'Carbs';

  @override
  String get carbsG => '🌾 Carbs (g)';

  @override
  String get carbsShort => 'carbs';

  @override
  String get changeQuantity => 'Change amount';

  @override
  String get chest => 'Chest';

  @override
  String get cholesterolMg => 'Cholesterol (mg)';

  @override
  String get close => 'Close';

  @override
  String get consumptionLabel => 'Consumed';

  @override
  String get cookingTab => 'Instructions';

  @override
  String get createCustomDish => 'Create custom dish';

  @override
  String get createDishTitle => 'Create dish';

  @override
  String get dataUnavailable => 'Data unavailable';

  @override
  String get datePickerHelp => 'Select a day';

  @override
  String get defaultDishName => 'Dish';

  @override
  String get deleted => 'Deleted';

  @override
  String get detailedNutrients => 'Detailed nutrients';

  @override
  String get detailsTooltip => 'Details';

  @override
  String get diaryToday => 'Today\'s diary';

  @override
  String get diaryTodaySelected => '✓ Today\'s diary';

  @override
  String get dishNameHint => 'Dish name';

  @override
  String get dishSaved => 'Dish saved!';

  @override
  String get emptyMeal => 'Empty for now';

  @override
  String entrySubtitle(String name, String calories) {
    return '$name • $calories kcal';
  }

  @override
  String entrySubtitleWithGrams(String name, String grams, String calories) {
    return '$name — ${grams}g • $calories kcal';
  }

  @override
  String get fat => 'Fat';

  @override
  String get fatG => '🧈 Fat (g)';

  @override
  String get fatsShort => 'fat';

  @override
  String get favourites => 'Favorites';

  @override
  String get fiber => 'Fiber';

  @override
  String get fiberG => 'Fiber (g)';

  @override
  String foodAddedToMeal(String name, String meal) {
    return '$name added to $meal';
  }

  @override
  String get foodAdditivesTab => 'FOOD ADDITIVES';

  @override
  String get frequentSearches => 'Most frequent';

  @override
  String get friendFallback => 'friend';

  @override
  String get goal => 'Goal';

  @override
  String get gotIt => 'Got it';

  @override
  String get gramsLabel => 'Grams';

  @override
  String get height => 'Height';

  @override
  String heightValue(String value) {
    return '$value cm';
  }

  @override
  String get hips => 'Hips';

  @override
  String get howManyGrams => 'How many grams to add?';

  @override
  String ingredientLine(String grams, String kcal) {
    return '${grams}g · $kcal kcal';
  }

  @override
  String get ingredients => 'Ingredients';

  @override
  String get ingredientsTab => 'Ingredients';

  @override
  String kcalPer100g(String kcal) {
    return '$kcal kcal / 100 g';
  }

  @override
  String kcalPerServing(String calories) {
    return '$calories kcal / serving';
  }

  @override
  String kcalRing(String consumed, String limit) {
    return '$consumed / $limit kcal';
  }

  @override
  String get kcalShort => 'kcal';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String get logParameters => 'Log parameters';

  @override
  String get logViaApri => 'Log via Apri';

  @override
  String get logViaApriSubtitle => 'Photo and AI estimate';

  @override
  String get logWeight => 'Log weight';

  @override
  String get logWeightManual => 'Enter weight manually';

  @override
  String get macroCarbsInfo =>
      'The recommended target comes from your profile (users/targetCarbsG).';

  @override
  String get macroCarbsShort => 'CARB';

  @override
  String get macroCarbsTitle => 'Carbs';

  @override
  String get macroFatInfo =>
      'The recommended target comes from your profile (users/targetFatG).';

  @override
  String get macroFatShort => 'FAT';

  @override
  String get macroFatTitle => 'Fat';

  @override
  String get macroProteinInfo =>
      'The recommended target comes from your profile (users/targetProteinG).';

  @override
  String get macroProteinShort => 'PROT';

  @override
  String get macroProteinTitle => 'Protein';

  @override
  String macroRow(String label, String current, String goal) {
    return '$label: $current/${goal}g';
  }

  @override
  String macroValue(String label, String value) {
    return '$label: $value g';
  }

  @override
  String get mainNutrients => 'Main nutrients';

  @override
  String get manualEntry => 'Log values';

  @override
  String get manualEntryTitle => 'Log values';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealSnack => 'Snack';

  @override
  String get mealSnack2 => 'Second snack';

  @override
  String get mealSnack3 => 'Third snack';

  @override
  String get mealTypeLabel => 'Meal';

  @override
  String get mealsSectionTitle => 'Meals';

  @override
  String get measurementsSection => 'Measurements';

  @override
  String get myDishes => 'My dishes';

  @override
  String get myDishesSelected => '✓ My dishes';

  @override
  String get myMetrics => 'My metrics';

  @override
  String get myProgress => 'My progress';

  @override
  String get neck => 'Neck';

  @override
  String get newGramsTitle => 'New grams';

  @override
  String get noCaloriesPer100g => 'No calorie data per 100 g';

  @override
  String get noSavedDishes => 'No saved dishes in your journal yet.';

  @override
  String get notEnoughChartData => 'Not enough data for chart';

  @override
  String get notEnoughData => 'Not enough data';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get nutritionPer100g => 'Nutrition (per 100 g)';

  @override
  String get nutritionalValueTab => 'NUTRITION FACTS';

  @override
  String get parametersUpdated => 'Parameters updated successfully!';

  @override
  String get period30d => '30d';

  @override
  String get period7d => '7d';

  @override
  String get period90d => '90d';

  @override
  String get periodAll => 'All';

  @override
  String get potassiumMg => 'Potassium (mg)';

  @override
  String get productOrDishNameHint => 'Product or dish name';

  @override
  String get productsMinChars =>
      'Enter at least 2 characters to search Open Food Facts.';

  @override
  String get protein => 'Protein';

  @override
  String get proteinG => '🥩 Protein (g)';

  @override
  String get proteinsShort => 'protein';

  @override
  String get quantity => 'Amount';

  @override
  String get quantityUpdated => 'Amount updated';

  @override
  String get quickAdd => 'Add';

  @override
  String get quickApri => 'Apri';

  @override
  String get quickBarcode => 'Barcode';

  @override
  String get quickPhoto => 'Photo';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String recipeMacrosLine(
    String calories,
    String protein,
    String fat,
    String carbs,
  ) {
    return '$calories kcal per serving · P $protein g · F $fat g · C $carbs g';
  }

  @override
  String get recipeNotFound => 'Recipe not found';

  @override
  String get recipeTitle => 'Recipe';

  @override
  String get retry => 'Retry';

  @override
  String get returnToToday => 'Return to today';

  @override
  String get saturatedFatG => 'Saturated fat (g)';

  @override
  String get saveDish => 'Save dish';

  @override
  String get saveMeasurements => 'Save measurements';

  @override
  String get saveMeasurementsFailed =>
      'Could not save measurements. Please try again.';

  @override
  String get saveTo => 'Save to';

  @override
  String get saveWorkout => 'Save workout';

  @override
  String get saved => 'Saved';

  @override
  String get savedExclamation => 'Saved!';

  @override
  String get searchEmptyHint =>
      'Start searching or pick a product on other tabs.';

  @override
  String get searchHint => 'Search products, dishes, recipes...';

  @override
  String get selectActivity => 'Select an activity';

  @override
  String get serving100g => '100 g';

  @override
  String get serving100ml => '100 ml';

  @override
  String get serving10g => '10 g';

  @override
  String get serving150g => '150 g';

  @override
  String get serving200g => '200 g';

  @override
  String get serving250g => '250 g';

  @override
  String get serving250ml => '250 ml';

  @override
  String get serving50g => '50 g';

  @override
  String get serving50ml => '50 ml';

  @override
  String get serving5g => '5 g';

  @override
  String get servingEggLarge70 => 'large (70 g)';

  @override
  String get servingEggPiece55 => 'piece (55 g)';

  @override
  String get servingGlass200 => 'glass (200 ml)';

  @override
  String get servingHandful30 => 'handful (30 g)';

  @override
  String get servingPiece150 => 'piece (150 g)';

  @override
  String get servingPortion100 => 'serving (100 g)';

  @override
  String get servingPortion150 => 'serving (150 g)';

  @override
  String get servingPortion200 => 'serving (200 g)';

  @override
  String get servingPortion50 => 'serving (50 g)';

  @override
  String get servingRecipePortion => 'recipe serving';

  @override
  String get servingSlice20 => 'slice (20 g)';

  @override
  String get servingSlice30 => 'slice (30 g)';

  @override
  String get servingSlice50 => 'slice (50 g)';

  @override
  String get servingUnitG => 'g';

  @override
  String get servingUnitMl => 'ml';

  @override
  String get servingsCount => 'Number of servings:';

  @override
  String get servingsShort => 'serv.';

  @override
  String get sodiumMg => 'Sodium (mg)';

  @override
  String get statisticsTab => 'Statistics';

  @override
  String get sugarG => 'Sugar (g)';

  @override
  String get tabAll => 'All';

  @override
  String get tabDishes => 'Dishes';

  @override
  String get tabProducts => 'Products';

  @override
  String get tabRecipes => 'Recipes';

  @override
  String get tapToUpdate => 'Tap to update';

  @override
  String get todayShort => 'Today';

  @override
  String get totalDishWeight => 'g — total dish weight';

  @override
  String get unitG => 'g';

  @override
  String get unitGram => 'g';

  @override
  String get unitL => 'L';

  @override
  String get unitLabel => 'Unit';

  @override
  String get unitMl => 'ml';

  @override
  String get unitPiece => 'piece';

  @override
  String get unitServing => 'serving';

  @override
  String get userNotAuthorized => 'User is not signed in';

  @override
  String get waist => 'Waist';

  @override
  String get waterAdd250 => '+250 ml';

  @override
  String get waterAdd500 => '+500 ml';

  @override
  String get waterChart => 'Water';

  @override
  String waterProgress(String percent, String ml) {
    return '$percent% of goal · $ml ml';
  }

  @override
  String get waterTitle => 'Water';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weight => 'Weight';

  @override
  String get weightExample => 'For example 72.5';

  @override
  String get weightKgTitle => 'Weight, kg';

  @override
  String weightValue(String value) {
    return '$value kg';
  }

  @override
  String yourBmi(String value, String label) {
    return 'Your BMI: $value — $label';
  }

  @override
  String get barcodeScannerHint => 'Point the camera at the barcode';

  @override
  String get barcodeScannerTitle => 'Barcode scanning';

  @override
  String get createGoalDeadline => 'Deadline';

  @override
  String get createGoalDescriptionLabel => 'Description';

  @override
  String get createGoalNameLabel => 'Name';

  @override
  String get createGoalSubmit => 'Create goal';

  @override
  String get createGoalTargetLabel => 'Target value';

  @override
  String get createGoalTitle => 'New goal';

  @override
  String get createGoalTypeCalories => 'Kcal';

  @override
  String get createGoalTypeCustom => 'Custom';

  @override
  String get createGoalTypeWater => 'Water';

  @override
  String get createGoalTypeWeight => 'Weight';

  @override
  String get createGoalTypeWorkout => 'Workout';

  @override
  String get createGoalUnitCustom => 'units';

  @override
  String get createGoalUnitGlasses => 'glasses';

  @override
  String get createGoalUnitKcal => 'kcal';

  @override
  String get createGoalUnitKg => 'kg';

  @override
  String get createGoalUnitLabel => 'Units';

  @override
  String get createGoalUnitTimes => 'times';

  @override
  String get createGoalValidation => 'Fill in the name and target';

  @override
  String get foodDetailAdd => 'Add';

  @override
  String get foodDetailAddIngredient => 'Add ingredient';

  @override
  String get foodDetailAddIngredientRequired => 'Add at least one ingredient.';

  @override
  String get foodDetailAddToJournal => '✓ Add to journal';

  @override
  String get foodDetailAddedToJournal => 'Added to journal';

  @override
  String get foodDetailAmountLabel => 'Amount';

  @override
  String get foodDetailCancel => 'Cancel';

  @override
  String get foodDetailCarbs => '🌾 Carbs';

  @override
  String get foodDetailCheckIngredients => 'Check ingredient names and grams.';

  @override
  String get foodDetailChooseMeal => 'Choose a meal';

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
  String get foodDetailEdit => 'Edit';

  @override
  String get foodDetailEnergyTitle => 'Energy';

  @override
  String get foodDetailFat => '🧈 Fat';

  @override
  String get foodDetailFavouriteUpdateFailed => 'Could not update favorites';

  @override
  String foodDetailGramsDialogTitle(String name) {
    return 'Grams: $name';
  }

  @override
  String get foodDetailGramsLabel => 'Grams';

  @override
  String get foodDetailGramsSuffix => 'g';

  @override
  String foodDetailIngredientGrams(String grams) {
    return '$grams g';
  }

  @override
  String get foodDetailIngredientsSaved => 'Ingredients saved!';

  @override
  String get foodDetailIngredientsTitle => 'Ingredients';

  @override
  String foodDetailKcalGoal(String goal) {
    return '/ $goal kcal';
  }

  @override
  String foodDetailKcalValue(String value) {
    return '$value kcal';
  }

  @override
  String get foodDetailMealBreakfast => 'Breakfast';

  @override
  String get foodDetailMealChosenAfterAdd =>
      'Meal is chosen after tapping \"Add to journal\".';

  @override
  String get foodDetailMealDinner => 'Dinner';

  @override
  String get foodDetailMealLunch => 'Lunch';

  @override
  String get foodDetailMealSnack => 'Snack';

  @override
  String get foodDetailNoIngredientsYet =>
      'No ingredients yet. Tap \"Edit\" to add.';

  @override
  String get foodDetailNoMacroData => 'No macro data for the chart';

  @override
  String get foodDetailNutrientsTitle => 'Nutrients';

  @override
  String get foodDetailProtein => '🥩 Protein';

  @override
  String get foodDetailSave => 'Save';

  @override
  String get foodDetailSourceApriCreated => 'Created in Apri';

  @override
  String get foodDetailSourceCustom => 'My dish';

  @override
  String get foodDetailSourceLocal => 'Local database';

  @override
  String get foodDetailSourceManual => 'Manual';

  @override
  String get foodDetailSourceRecipe => 'ApriGoal recipe';

  @override
  String get geminiErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get geminiErrorNoNetwork => 'No internet connection.';

  @override
  String get geminiErrorRateLimit =>
      'Too many requests. Wait a minute and try again.';

  @override
  String get goalsDelete => 'Delete';

  @override
  String get goalsEmptyActive => 'Add your first goal (+)';

  @override
  String get goalsEmptyCompleted => 'No completed goals';

  @override
  String goalsErrorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String get goalsMarkDone => 'Done';

  @override
  String goalsProgress(String current, String target, String unit) {
    return '$current / $target $unit';
  }

  @override
  String get goalsScreenTitle => 'SMART goals';

  @override
  String get goalsTabActive => 'Active';

  @override
  String get goalsTabCompleted => 'Completed';

  @override
  String get monthApril => 'April';

  @override
  String get monthAugust => 'August';

  @override
  String get monthDecember => 'December';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthJuly => 'July';

  @override
  String get monthJune => 'June';

  @override
  String get monthMarch => 'March';

  @override
  String get monthMay => 'May';

  @override
  String get monthNovember => 'November';

  @override
  String get monthOctober => 'October';

  @override
  String get monthSeptember => 'September';

  @override
  String get notificationChannelWater => 'Water';

  @override
  String get notificationChannelWaterDesc => 'Reminders to drink water';

  @override
  String get notificationChannelWeight => 'Weight';

  @override
  String get notificationChannelWeightDesc => 'Weekly weigh-in';

  @override
  String get notificationChannelWorkout => 'Workout';

  @override
  String get notificationChannelWorkoutDesc => 'Workout reminders';

  @override
  String get notificationTestBody =>
      'If you see this — local notifications work! 🎉';

  @override
  String get notificationTestTitle => 'Aprigoal test';

  @override
  String get notificationWaterBody => 'Don\'t forget to drink water 💧';

  @override
  String get notificationWaterTitle => 'Time for water';

  @override
  String get notificationWeightBody => 'Time to weigh in ⚖️';

  @override
  String get notificationWeightTitle => 'Weight';

  @override
  String get notificationWorkoutBody => 'Time to move 🏋️';

  @override
  String get notificationWorkoutTitle => 'Workout';

  @override
  String notificationsDailyAt(String time) {
    return 'Daily at $time';
  }

  @override
  String get notificationsTestButton => 'Test notification';

  @override
  String get notificationsTestSent => 'Sent!';

  @override
  String get notificationsWaterReminder => 'Water reminder';

  @override
  String get notificationsWaterTime => 'Water time';

  @override
  String get notificationsWeightMonday => 'Weigh-in every Monday at 09:00';

  @override
  String get notificationsWorkoutReminder => 'Workout reminder';

  @override
  String get notificationsWorkoutTime => 'Workout time';

  @override
  String get profileActivityHighSubtitle =>
      'Intense workouts 6–7 times per week.';

  @override
  String get profileActivityHighTitle => 'Active';

  @override
  String get profileActivityLightSubtitle =>
      'Walks, light workouts 1–3 times per week.';

  @override
  String get profileActivityLightTitle => 'Light';

  @override
  String get profileActivityModerateSubtitle => 'Workouts 3–5 times per week.';

  @override
  String get profileActivityModerateTitle => 'Moderate';

  @override
  String get profileActivitySedentarySubtitle =>
      'Desk job, little or no exercise.';

  @override
  String get profileActivitySedentaryTitle => 'Sedentary';

  @override
  String get profileActivityVeryHighSubtitle =>
      'Twice daily or physical labor.';

  @override
  String get profileActivityVeryHighTitle => 'Athletic';

  @override
  String get profileCustomKcalLabel => 'Daily calorie target, kcal';

  @override
  String get profileCustomKcalValidation =>
      'Enter daily calorie target (800–8000)';

  @override
  String get profileCustomSave => 'Save';

  @override
  String get profileCustomSaved => 'Saved';

  @override
  String get profileCustomSettingsTitle => 'Custom settings';

  @override
  String get profileCustomWaterHelper => 'For example 2000 ml';

  @override
  String get profileCustomWaterLabel => 'Water goal, ml per day';

  @override
  String get profileCustomWaterValidation => 'Water goal: 500–6000 ml';

  @override
  String get profileEditEmailHelper => 'Email change coming soon in the app';

  @override
  String get profileEditEmailLabel => 'Email';

  @override
  String get profileEditNameLabel => 'Name';

  @override
  String get profileEditSave => 'Save';

  @override
  String get profileEditSaved => 'Saved';

  @override
  String get profileEditTitle => 'Profile';

  @override
  String get profileGoalsActivityLevel => 'Activity level';

  @override
  String get profileGoalsBirthDate => 'Date of birth';

  @override
  String get profileGoalsCurrentWeight => 'Current weight';

  @override
  String get profileGoalsCurrentWeightDialog => 'Current weight (kg)';

  @override
  String profileGoalsEstimatedNorm(String kcal) {
    return 'Estimated target now: $kcal kcal';
  }

  @override
  String get profileGoalsFemale => 'Female';

  @override
  String get profileGoalsGainWeight => 'Gain weight';

  @override
  String get profileGoalsGender => 'Sex';

  @override
  String get profileGoalsHeight => 'Height';

  @override
  String get profileGoalsHeightDialog => 'Height (cm)';

  @override
  String profileGoalsHeightValue(String value) {
    return '$value cm';
  }

  @override
  String get profileGoalsHeightWeight => 'Height and weight';

  @override
  String get profileGoalsLoseWeight => 'Lose weight';

  @override
  String get profileGoalsMainGoal => 'Main goal';

  @override
  String get profileGoalsMaintain => 'Maintain weight';

  @override
  String get profileGoalsMale => 'Male';

  @override
  String get profileGoalsPickDate => 'Select date';

  @override
  String get profileGoalsPreferNotSay => 'Prefer not to say';

  @override
  String get profileGoalsSave => 'Save';

  @override
  String profileGoalsSavedNorm(String kcal) {
    return 'Saved. New target: $kcal kcal/day';
  }

  @override
  String get profileGoalsTargetWeight => 'Target weight';

  @override
  String get profileGoalsTargetWeightDialog => 'Target weight (kg)';

  @override
  String get profileGoalsTitle => 'Goal and parameters';

  @override
  String profileGoalsWeightValue(String value) {
    return '$value kg';
  }

  @override
  String get profileNotificationsTitle => 'Tips and notifications';

  @override
  String get recipesCatalogBakedSalmon => 'Baked salmon';

  @override
  String get recipesCatalogBorscht => 'Ukrainian borscht';

  @override
  String get recipesCatalogBuckwheatVeg => 'Buckwheat with vegetables';

  @override
  String get recipesCatalogCaesarSalad => 'Caesar salad';

  @override
  String get recipesCatalogCheeseVarenyky => 'Cheese varenyky';

  @override
  String get recipesCatalogChickenBulgur => 'Chicken breast with bulgur';

  @override
  String get recipesCatalogGrilledChicken => 'Grilled chicken breast';

  @override
  String recipesCatalogKcalTime(String kcal, String time) {
    return '$kcal kcal · $time';
  }

  @override
  String get recipesCatalogOatmealBerries => 'Oatmeal with berries';

  @override
  String get recipesCatalogSyrniki => 'Syrniki with yogurt';

  @override
  String get recipesCatalogVeggieOmelet => 'Vegetable omelet';

  @override
  String get recipesComingSoon => 'Recipe will be available soon';

  @override
  String get recipesFavourites => 'Favorites';

  @override
  String get recipesFilterAll => 'All';

  @override
  String get recipesFilterDishes => 'Dishes';

  @override
  String get recipesFilterMine => 'Mine';

  @override
  String get recipesFilterProducts => 'Products';

  @override
  String get recipesFrequentSearches => 'Frequent searches';

  @override
  String get recipesNothingFound => 'Nothing found';

  @override
  String get recipesRecentSearches => 'Recent searches';

  @override
  String get recipesScreenTitle => 'Nutrition';

  @override
  String get recipesSearchHint => 'Search products, dishes...';

  @override
  String get recipesTabMyDishes => 'My dishes';

  @override
  String get recipesTabRecipes => 'Recipes';

  @override
  String get visionAddFoodButton => '+ Add';

  @override
  String get visionAddFoodFailedGeneric =>
      'Could not log dish — clarify name and calories.';

  @override
  String visionAddFoodFailedNamed(String food) {
    return 'Couldn\'t find \"$food\" and no valid data to log. Try \"Recipes\" or add calories.';
  }

  @override
  String get visionAskGramsDefault =>
      'Please say how many grams or portions — a number or \"plate\", \"serving\", \"glass\".';

  @override
  String visionAskGramsFood(String food) {
    return 'How many grams of \"$food\" did you eat? A number is fine.';
  }

  @override
  String get visionAskGramsGeneric =>
      'How many grams or what portion? Enter a number or \"plate\", \"serving\".';

  @override
  String visionAskGramsQuestion(String food) {
    return 'How many grams of $food did you eat?';
  }

  @override
  String get visionCamera => 'Camera';

  @override
  String get visionClipboardEmpty => '(Message with no text)';

  @override
  String get visionClipboardPhoto => '(Photo)';

  @override
  String get visionClose => 'Close';

  @override
  String get visionConfirmCancelled => 'OK, I won\'t log it.';

  @override
  String get visionCopied => 'Copied';

  @override
  String get visionCopy => 'Copy';

  @override
  String get visionCopyMealFailed =>
      'Could not copy the meal. Check dates and meal name.';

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
    return 'Copied $meal from $sourceDate to $days days ($fromDate — $toDate, $perDay items/day, $mode).';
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
    return '$verb $meal from $sourceDate to $targetDate ($count $countLabel).';
  }

  @override
  String visionCopyMealSourceEmpty(String meal, String date) {
    return 'No entries in $meal on $date — nothing to copy.';
  }

  @override
  String get visionCopyModeAppend => 'append';

  @override
  String get visionCopyModeReplace => 'replace';

  @override
  String get visionCopyVerbAppend => 'Added';

  @override
  String get visionCopyVerbReplace => 'Set';

  @override
  String get visionCreateDishFailed =>
      'Could not create dish — check ingredients and amounts.';

  @override
  String get visionCreateDishNeedIngredients =>
      'Dish name and ingredients with grams are required.';

  @override
  String get visionDefaultDishName => 'Dish';

  @override
  String get visionDefaultFoodName => 'this food';

  @override
  String get visionDefaultPhotoFoodName => 'Food from photo';

  @override
  String get visionDisclaimer =>
      'Apri is an AI assistant. It can make mistakes. Advice does not replace medical consultation.';

  @override
  String get visionDishCreatedGeneric => 'Dish created!';

  @override
  String visionDishCreatedNamed(String name) {
    return 'Dish \"$name\" created!';
  }

  @override
  String get visionDishSavedGeneric => 'Dish saved to \"My dishes\".';

  @override
  String visionDishSavedNamed(String name) {
    return 'Dish \"$name\" saved to \"My dishes\".';
  }

  @override
  String get visionEdit => 'Edit';

  @override
  String get visionErrorBadDate =>
      'Could not parse the date. Enter DD.MM.YYYY or \"today\" / \"yesterday\".';

  @override
  String get visionErrorBadOffset => 'Invalid day offset.';

  @override
  String get visionErrorDuringRecord => 'Error while logging. Try again.';

  @override
  String get visionErrorEmptyModelResponse => 'Empty response from the model';

  @override
  String get visionErrorFutureDate =>
      'Date cannot be in the future. Choose today, yesterday, or a past date.';

  @override
  String get visionErrorMissingApiKey =>
      'Add GEMINI_API_KEY via --dart-define=GEMINI_API_KEY=...';

  @override
  String get visionErrorNoMetrics =>
      'No measurements to save. Add at least one value.';

  @override
  String get visionErrorNotAuthorized => 'User is not signed in';

  @override
  String visionErrorRecordFoodNamed(String food) {
    return 'Could not log \"$food\" with this data. Check the database or calories.';
  }

  @override
  String get visionErrorRecordGeneric =>
      'Could not log — clarify the name or add the dish in \"Recipes\".';

  @override
  String get visionErrorSaveDataFailed => 'Could not save data. Try again.';

  @override
  String get visionErrorUnsupportedFunction => 'Function is not supported.';

  @override
  String visionFoodAddedToJournal(String name) {
    return '$name added to your journal!';
  }

  @override
  String get visionFoodNotFoundGeneric =>
      'Couldn\'t find this dish. Add it manually or via \"Recipes\".';

  @override
  String visionFoodNotFoundNamed(String food) {
    return 'Couldn\'t find \"$food\" in your dishes or database. Try clarifying the name or \"Recipes\".';
  }

  @override
  String get visionGallery => 'Gallery';

  @override
  String visionGramsValue(String value) {
    return '$value g';
  }

  @override
  String get visionHeaderSubtitle => 'AI assistant';

  @override
  String get visionImageCuePhoto => 'photo';

  @override
  String get visionInputHint => 'Message Apri...';

  @override
  String visionKcalValue(String value) {
    return '$value kcal';
  }

  @override
  String visionMealGramsLine(String meal, String grams) {
    return '$meal  •  $grams g';
  }

  @override
  String get visionMeasurementLabelBiceps => 'biceps circumference';

  @override
  String get visionMeasurementLabelCalf => 'calf circumference';

  @override
  String get visionMeasurementLabelChest => 'chest circumference';

  @override
  String get visionMeasurementLabelGeneric => 'measurement';

  @override
  String get visionMeasurementLabelHips => 'hip circumference';

  @override
  String get visionMeasurementLabelNeck => 'neck circumference';

  @override
  String get visionMeasurementLabelWaist => 'waist circumference';

  @override
  String get visionMeasurementLabelWeight => 'weight';

  @override
  String get visionMeasurementSaveFailed => 'Could not save measurement.';

  @override
  String visionMeasurementSavedLabel(String label, String value, String unit) {
    return 'Saved $label: $value$unit';
  }

  @override
  String visionMeasurementsSaved(String date, String details) {
    return '✓ Saved for $date: $details.';
  }

  @override
  String visionMetricBiceps(String value) {
    return 'biceps $value cm';
  }

  @override
  String visionMetricCalf(String value) {
    return 'calf $value cm';
  }

  @override
  String visionMetricChest(String value) {
    return 'chest $value cm';
  }

  @override
  String visionMetricHips(String value) {
    return 'hips $value cm';
  }

  @override
  String visionMetricNeck(String value) {
    return 'neck $value cm';
  }

  @override
  String visionMetricWaist(String value) {
    return 'waist $value cm';
  }

  @override
  String visionMetricWeight(String value) {
    return 'weight $value kg';
  }

  @override
  String get visionNo => 'No';

  @override
  String get visionNoPendingConfirmation => 'No pending confirmation.';

  @override
  String get visionPhotoAnalysisTitle => 'Photo analysis';

  @override
  String visionPhotoFoodMacrosLine(String grams, String calories) {
    return '~$grams g  •  $calories kcal';
  }

  @override
  String get visionPosPerDay => 'items/day';

  @override
  String get visionPositionSingular => 'item';

  @override
  String get visionPositionsPlural => 'items';

  @override
  String get visionQuickChipAnalyzeDay => 'Analyze my day';

  @override
  String get visionQuickChipAteEggBreakfast => 'I had eggs for breakfast';

  @override
  String get visionQuickChipCopyYesterdayBreakfast =>
      'Copy yesterday\'s breakfast';

  @override
  String get visionQuickChipLunchSuggestion => 'What should I eat for lunch?';

  @override
  String get visionQuickChipWeighedMorning => 'I weighed myself this morning';

  @override
  String get visionRecordToJournal => 'Log to journal';

  @override
  String visionRecordedFoodEnjoy(String food, String meal) {
    return 'Logged \"$food\" to $meal — enjoy!';
  }

  @override
  String visionRecordedFoodGrams(String food, String meal, String grams) {
    return 'Logged \"$food\" to $meal — $grams g.';
  }

  @override
  String get visionRecordedToJournal => 'Logged to your journal.';

  @override
  String get visionSaveFailedShort => 'Could not save.';

  @override
  String get visionSavedShort => '✓ Saved.';

  @override
  String get visionSavedToJournal => '✅ Logged to journal!';

  @override
  String get visionSavedToMyDishes => 'Saved to \"My dishes\"';

  @override
  String get visionSettingsSoon => 'Settings — coming soon';

  @override
  String get visionSpeakNow => 'Speak…';

  @override
  String get visionSpeechUnavailable => 'Speech recognition is unavailable';

  @override
  String visionTodayStats(
    String calories,
    String target,
    String left,
    String protein,
    String fat,
    String carbs,
  ) {
    return 'Today\'s stats: $calories kcal of about $target kcal (about $left kcal left). Protein ~$protein g, fat ~$fat g, carbs ~$carbs g.';
  }

  @override
  String get visionTypingAnalyzingDiet => 'Apri is analyzing your diet...';

  @override
  String get visionTypingCountingCalories => 'Apri is counting calories...';

  @override
  String get visionTypingDefault => 'Apri is typing a reply...';

  @override
  String get visionTypingRecordingJournal =>
      'Apri is logging to your journal...';

  @override
  String get visionTypingSearchingRecipes => 'Apri is searching for recipes...';

  @override
  String get visionUnknownConfirmationType => 'Unknown confirmation type.';

  @override
  String get visionWelcomeMessage =>
      'Hi! I\'m Apri — I help with nutrition and your journal. Tell me what you ate today or ask about calories and weight.\n\nReminder: I can make mistakes; health decisions belong with your doctor.';

  @override
  String get visionYes => 'Yes';

  @override
  String get searchMyDishesHint => 'Search my dishes';

  @override
  String get createDishTooltip => 'Create dish';

  @override
  String loadErrorWithDetail(String error) {
    return 'Load error: $error';
  }

  @override
  String get loadErrorCheckInternet =>
      'Load failed. Check your internet connection.';

  @override
  String get noDishesYet => 'No dishes yet';

  @override
  String get createFirstDishHint => 'Create your first dish\nor ask Apri';

  @override
  String get pickIngredientTitle => 'Pick an ingredient';

  @override
  String get searchTitle => 'Search';

  @override
  String get googleSignInCancelled => 'Cancelled by user';

  @override
  String copyTooManyDays(String max) {
    return 'Too many days to copy (max. $max)';
  }

  @override
  String get noCalorieData => 'No calorie data';

  @override
  String kcalPer100gManual(String kcal) {
    return '$kcal kcal / 100 g · manual';
  }

  @override
  String kcalPer100gLocal(String kcal) {
    return '$kcal kcal / 100 g · local';
  }

  @override
  String get oneServing => '1 serving';
}
