/// API Constants for Trajectory app
class ApiConstants {
  // Base URL - change for production
  static const String baseUrl = 'http://localhost:8000';
  
  // Auth endpoints
  static const String login = '/api/v1/auth/login';
  static const String register = '/api/v1/auth/register';
  static const String refreshToken = '/api/v1/auth/refresh';
  static const String me = '/api/v1/auth/me';
  
  // Goals endpoints
  static const String goals = '/api/v1/goals';
  static String goalById(String id) => '/api/v1/goals/$id';
  static String goalsByHorizon(String horizon) => '/api/v1/goals/horizon/$horizon';
  
  // Tasks endpoints
  static const String tasks = '/api/v1/tasks';
  static const String todayTask = '/api/v1/tasks/today';
  static const String weeklyTasks = '/api/v1/tasks/week';
  static String taskById(String id) => '/api/v1/tasks/$id';
  static String completeTask(String id) => '/api/v1/tasks/$id/complete';
  
  // Progress endpoints
  static const String progress = '/api/v1/progress';
  static const String dailyCheckin = '/api/v1/progress/checkin';
  static const String streaks = '/api/v1/progress/streak';
  static const String weeklyProgress = '/api/v1/progress/weekly';
  static const String monthlyProgress = '/api/v1/progress/monthly';
  
  // Onboarding endpoints
  static const String onboarding = '/api/v1/onboarding';
  static const String onboardingComplete = '/api/v1/onboarding/complete';
  
  // Timeout settings
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
