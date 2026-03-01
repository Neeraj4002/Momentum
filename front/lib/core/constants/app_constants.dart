/// App-wide constants for Trajectory
class AppConstants {
  // App info
  static const String appName = 'Trajectory';
  static const String appTagline = 'Direction over time';
  
  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeKey = 'theme_mode';
  
  // Onboarding
  static const int totalOnboardingScreens = 8;
  
  // Time horizons
  static const List<int> timeHorizonOptions = [5, 10];
  
  // Life directions
  static const List<String> lifeDirections = [
    'Career / Job',
    'Skills',
    'Money / Independence',
    'Health',
    'Side projects / Startup',
    'Higher studies',
  ];
  
  // Daily time commitment options (in minutes)
  static const List<int> dailyTimeOptions = [15, 30, 60, 90];
  
  // Max skills per year
  static const int maxYearlySkills = 3;
  
  // Timer settings
  static const int defaultPomodoroMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
}
