enum UserRole { jobSeeker, employer }

class AppConstants {
  static const String appName = 'AR Jobs';
  static const String storageBox = 'ar_jobs_box';
  static const double padding = 16;
}

extension UserRoleX on UserRole {
  String get value => this == UserRole.jobSeeker ? 'job_seeker' : 'employer';
  String get label => this == UserRole.jobSeeker ? 'Job Seeker' : 'Employer';

  static UserRole fromValue(String value) {
    if (value == 'employer') {
      return UserRole.employer;
    }
    return UserRole.jobSeeker;
  }
}
