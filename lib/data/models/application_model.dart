enum ApplicationStatus { applied, shortlisted, interview, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.rejected:
        return 'Rejected';
    }
  }

  String get value {
    switch (this) {
      case ApplicationStatus.applied:
        return 'applied';
      case ApplicationStatus.shortlisted:
        return 'shortlisted';
      case ApplicationStatus.interview:
        return 'interview';
      case ApplicationStatus.rejected:
        return 'rejected';
    }
  }

  static ApplicationStatus fromValue(String value) {
    switch (value) {
      case 'shortlisted':
        return ApplicationStatus.shortlisted;
      case 'interview':
        return ApplicationStatus.interview;
      case 'rejected':
        return ApplicationStatus.rejected;
      default:
        return ApplicationStatus.applied;
    }
  }
}

class ApplicationModel {
  ApplicationModel({
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.appliedAt,
    required this.status,
    required this.resumePath,
    required this.coverLetter,
  });

  final String jobId;
  final String jobTitle;
  final String company;
  final DateTime appliedAt;
  ApplicationStatus status;
  final String resumePath;
  final String coverLetter;

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'jobTitle': jobTitle,
    'company': company,
    'appliedAt': appliedAt.toIso8601String(),
    'status': status.value,
    'resumePath': resumePath,
    'coverLetter': coverLetter,
  };

  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      ApplicationModel(
        jobId: json['jobId'] as String,
        jobTitle: json['jobTitle'] as String,
        company: json['company'] as String,
        appliedAt: DateTime.parse(json['appliedAt'] as String),
        status: ApplicationStatusX.fromValue(json['status'] as String),
        resumePath: json['resumePath'] as String? ?? '',
        coverLetter: json['coverLetter'] as String? ?? '',
      );
}
