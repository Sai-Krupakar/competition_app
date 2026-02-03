class AppConstants {
  // App Info
  static const String appName = 'Contest Hub';
  static const String appVersion = '1.0.0';
  
  // User Roles
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';
  
  // Contest Settings
  static const int maxLikesPerContest = 5;
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'gif'];
  static const List<String> allowedVideoFormats = ['mp4', 'mov', 'avi'];
  
  // Contest Status
  static const String statusDraft = 'draft';
  static const String statusActive = 'active';
  static const String statusEnded = 'ended';
  static const String statusCancelled = 'cancelled';
  
  // Contest Types
  static const String typePhoto = 'photo';
  static const String typeVideo = 'video';
  
  // Submission Status
  static const String submissionPending = 'pending';
  static const String submissionApproved = 'approved';
  static const String submissionRejected = 'rejected';
  
  // Error Messages
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorAuth = 'Authentication failed. Please login again.';
  
  // Success Messages
  static const String successLogin = 'Welcome back!';
  static const String successRegister = 'Account created successfully!';
  static const String successSubmission = 'Your entry has been submitted!';
  static const String successVote = 'Vote recorded successfully!';
}
