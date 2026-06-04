class UserProfileModel {
  UserProfileModel({
    required this.name,
    required this.dob,
    required this.location,
    required this.profileImagePath,
    required this.highestQualification,
    required this.degree,
    required this.fieldOfStudy,
    required this.collegeName,
    required this.yearOfPassing,
    required this.skills,
    required this.isFresher,
    required this.experienceCompany,
    required this.experienceRole,
    required this.experienceYears,
    required this.currentCtc,
    required this.experienceCertificatePath,
    required this.experienceNotes,
    required this.resumePath,
  });

  final String name;
  final String dob;
  final String location;
  final String profileImagePath;
  final String highestQualification;
  final String degree;
  final String fieldOfStudy;
  final String collegeName;
  final String yearOfPassing;
  final List<String> skills;
  final bool isFresher;
  final String experienceCompany;
  final String experienceRole;
  final String experienceYears;
  final String currentCtc;
  final String experienceCertificatePath;
  final String experienceNotes;
  final String resumePath;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'dob': dob,
    'location': location,
    'profileImagePath': profileImagePath,
    'highestQualification': highestQualification,
    'degree': degree,
    'fieldOfStudy': fieldOfStudy,
    'collegeName': collegeName,
    'yearOfPassing': yearOfPassing,
    'skills': skills,
    'isFresher': isFresher,
    'experienceCompany': experienceCompany,
    'experienceRole': experienceRole,
    'experienceYears': experienceYears,
    'currentCtc': currentCtc,
    'experienceCertificatePath': experienceCertificatePath,
    'experienceNotes': experienceNotes,
    'resumePath': resumePath,
  };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        name: json['name'] as String? ?? '',
        dob: json['dob'] as String? ?? '',
        location: json['location'] as String? ?? '',
        profileImagePath: json['profileImagePath'] as String? ?? '',
        highestQualification: json['highestQualification'] as String? ?? '',
        degree: json['degree'] as String? ?? '',
        fieldOfStudy: json['fieldOfStudy'] as String? ?? '',
        collegeName: json['collegeName'] as String? ?? '',
        yearOfPassing: json['yearOfPassing'] as String? ?? '',
        skills: List<String>.from(
          json['skills'] as List<dynamic>? ?? <String>[],
        ),
        isFresher: json['isFresher'] as bool? ?? true,
        experienceCompany: json['experienceCompany'] as String? ?? '',
        experienceRole: json['experienceRole'] as String? ?? '',
        experienceYears: json['experienceYears'] as String? ?? '',
        currentCtc: json['currentCtc'] as String? ?? '',
        experienceCertificatePath:
            json['experienceCertificatePath'] as String? ?? '',
        experienceNotes: json['experienceNotes'] as String? ?? '',
        resumePath: json['resumePath'] as String? ?? '',
      );
}
