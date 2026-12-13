class ApiUrls {
  ApiUrls._();
  static const String liveDomain = "https://api.alphatrack.app/";
  static const String localDomain = "http://88.198.112.109:5000/";
  static const String baseUrl = "${liveDomain}api/v1";
  static const String employeeLogin = "$baseUrl/auth/employee-login";
  static const String refreshToken = "$baseUrl/auth/refresh-token";
  // Employee access requests (no account yet): the person asks a company,
  // identified by the email it signs in with, to create their account.
  static const String accessRequest = "$baseUrl/access-requests";
  static const String accessRequestVerify = "$baseUrl/access-requests/verify";
  static const String accessRequestResendOtp =
      "$baseUrl/access-requests/resend-otp";
  static const String verifyAccount = "$baseUrl/auth/verify-account";
  static const String resendOtp = "$baseUrl/auth/resend-otp";
  static const String forgotPassword = "$baseUrl/auth/forget-password";
  static const String resetPassword = "$baseUrl/auth/reset-password";
  static const String changePasswrod = "$baseUrl/auth/change-password";
  static const String deleteAccount = "$baseUrl/auth/delete-account";

  static const String allProject = "$baseUrl/project";
  static const String projectStanding = "$baseUrl/project/standing";
  static const String singleProject = "$baseUrl/project/";
  static const String startTimer = "$baseUrl/timetracker/start";
  static const String openSessions = "$baseUrl/timetracker/open";
  static const String pauseTimer = "$baseUrl/timetracker/pause/";
  static const String resumeTimer = "$baseUrl/timetracker/resume/";
  static const String stopTimer = "$baseUrl/timetracker/stop/";
  static const String profile = "$baseUrl/user/profile";
  static const String leaveBalance = "$baseUrl/leavebalance/company/";
  static const String leaveManagement = "$baseUrl/leavemanagement";
  static const String updateProfile = "$baseUrl/user/profile";
  static const String allNotes = "$baseUrl/note?project=";
  static const String createNote = "$baseUrl/note/";
  static const String gallery = "$baseUrl/gallery/";
  static const String payroll = "$baseUrl/payrole";
  // Same host as REST by default (Socket.IO shares the API server). Override for
  // local backend: flutter run --dart-define=SOCKET_URL=http://host:port/
  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: liveDomain,
  );
  static const String breakHours = "$baseUrl/user/break-hours-chart";
  static const String worksHoursSummary =
      "$baseUrl/user/working-hours-summary?date=";
  static const String todayBreakPeriods =
      "$baseUrl/user/todays-break-periods?date=";
  static const String timeSummary = "$baseUrl/timetracker/summary";
  static const String dailySummary = "$baseUrl/timetracker/summary?date=";
  static const String notification = "$baseUrl/notifications";
  static const String notificationMarkAllRead = "$baseUrl/notifications/all";
  static const String notificationMarkReadBase = "$baseUrl/notifications/";
  static const String deviceRegister = "$baseUrl/devices/register";
  static const String deviceDeregisterBase = "$baseUrl/devices/";
  static const String notificationPreferences =
      "$baseUrl/notification-preferences";
}
