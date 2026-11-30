/// Глобальні константи ApriGoal.
abstract final class AppConstants {
  static const appName = 'Aprigoal';

  /// Gemini API key is never stored in the repo. Pass it at build time:
  /// flutter run --dart-define=GEMINI_API_KEY=your_key
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
}
