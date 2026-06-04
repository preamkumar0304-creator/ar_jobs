class EducationEntry {
  EducationEntry({
    required this.degree,
    required this.college,
    required this.university,
    required this.startYear,
    required this.endYear,
    required this.grade,
  });

  final String degree;
  final String college;
  final String university;
  final String startYear;
  final String endYear;
  final String grade;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'degree': degree,
    'college': college,
    'university': university,
    'startYear': startYear,
    'endYear': endYear,
    'grade': grade,
  };

  factory EducationEntry.fromJson(Map<String, dynamic> json) => EducationEntry(
    degree: json['degree'] as String? ?? '',
    college: json['college'] as String? ?? '',
    university: json['university'] as String? ?? '',
    startYear: json['startYear'] as String? ?? '',
    endYear: json['endYear'] as String? ?? '',
    grade: json['grade'] as String? ?? '',
  );
}

class ExperienceEntry {
  ExperienceEntry({
    required this.company,
    required this.role,
    required this.duration,
    required this.description,
    required this.currentlyWorking,
  });

  final String company;
  final String role;
  final String duration;
  final String description;
  final bool currentlyWorking;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'company': company,
    'role': role,
    'duration': duration,
    'description': description,
    'currentlyWorking': currentlyWorking,
  };

  factory ExperienceEntry.fromJson(Map<String, dynamic> json) => ExperienceEntry(
    company: json['company'] as String? ?? '',
    role: json['role'] as String? ?? '',
    duration: json['duration'] as String? ?? '',
    description: json['description'] as String? ?? '',
    currentlyWorking: json['currentlyWorking'] as bool? ?? false,
  );
}

class CertificationEntry {
  CertificationEntry({
    required this.name,
    required this.organization,
    required this.filePath,
  });

  final String name;
  final String organization;
  final String filePath;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'organization': organization,
    'filePath': filePath,
  };

  factory CertificationEntry.fromJson(Map<String, dynamic> json) =>
      CertificationEntry(
        name: json['name'] as String? ?? '',
        organization: json['organization'] as String? ?? '',
        filePath: json['filePath'] as String? ?? '',
      );
}

class SocialLinks {
  SocialLinks({
    required this.linkedIn,
    required this.github,
    required this.portfolio,
    required this.website,
    required this.instagram,
    required this.twitter,
  });

  final String linkedIn;
  final String github;
  final String portfolio;
  final String website;
  final String instagram;
  final String twitter;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'linkedIn': linkedIn,
    'github': github,
    'portfolio': portfolio,
    'website': website,
    'instagram': instagram,
    'twitter': twitter,
  };

  factory SocialLinks.fromJson(Map<String, dynamic> json) => SocialLinks(
    linkedIn: json['linkedIn'] as String? ?? '',
    github: json['github'] as String? ?? '',
    portfolio: json['portfolio'] as String? ?? '',
    website: json['website'] as String? ?? '',
    instagram: json['instagram'] as String? ?? '',
    twitter: json['twitter'] as String? ?? '',
  );

  factory SocialLinks.empty() => SocialLinks(
    linkedIn: '',
    github: '',
    portfolio: '',
    website: '',
    instagram: '',
    twitter: '',
  );
}

class JobPreference {
  JobPreference({
    required this.expectedSalary,
    required this.preferredLocations,
    required this.preferredCategories,
    required this.preferredJobType,
    required this.immediateJoiner,
    required this.preferredShift,
    required this.workType,
  });

  final String expectedSalary;
  final List<String> preferredLocations;
  final List<String> preferredCategories;
  final String preferredJobType;
  final bool immediateJoiner;
  final String preferredShift;
  final String workType;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'expectedSalary': expectedSalary,
    'preferredLocations': preferredLocations,
    'preferredCategories': preferredCategories,
    'preferredJobType': preferredJobType,
    'immediateJoiner': immediateJoiner,
    'preferredShift': preferredShift,
    'workType': workType,
  };

  factory JobPreference.fromJson(Map<String, dynamic> json) => JobPreference(
    expectedSalary: json['expectedSalary'] as String? ?? '',
    preferredLocations: List<String>.from(
      json['preferredLocations'] as List<dynamic>? ?? <dynamic>[],
    ),
    preferredCategories: List<String>.from(
      json['preferredCategories'] as List<dynamic>? ?? <dynamic>[],
    ),
    preferredJobType: json['preferredJobType'] as String? ?? '',
    immediateJoiner: json['immediateJoiner'] as bool? ?? false,
    preferredShift: json['preferredShift'] as String? ?? '',
    workType: json['workType'] as String? ?? '',
  );

  factory JobPreference.empty() => JobPreference(
    expectedSalary: '',
    preferredLocations: <String>[],
    preferredCategories: <String>[],
    preferredJobType: '',
    immediateJoiner: false,
    preferredShift: '',
    workType: '',
  );
}

class JobSeekerProfileDetailModel {
  JobSeekerProfileDetailModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.dob,
    required this.currentRole,
    required this.skills,
    required this.education,
    required this.experience,
    required this.certifications,
    required this.resumePath,
    required this.profileImagePath,
    required this.bannerImagePath,
    required this.preferredJobCategory,
    required this.location,
    required this.currentAddress,
    required this.aboutMe,
    required this.currentJobTitle,
    required this.companyName,
    required this.totalExperience,
    required this.currentSalary,
    required this.expectedSalary,
    required this.noticePeriod,
    required this.preferredShift,
    required this.workType,
    required this.isVerified,
    required this.socialLinks,
    required this.jobPreference,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String dob;
  final String currentRole;
  final List<String> skills;
  final List<EducationEntry> education;
  final List<ExperienceEntry> experience;
  final List<CertificationEntry> certifications;
  final String resumePath;
  final String profileImagePath;
  final String bannerImagePath;
  final String preferredJobCategory;
  final String location;
  final String currentAddress;
  final String aboutMe;
  final String currentJobTitle;
  final String companyName;
  final String totalExperience;
  final String currentSalary;
  final String expectedSalary;
  final String noticePeriod;
  final String preferredShift;
  final String workType;
  final bool isVerified;
  final SocialLinks socialLinks;
  final JobPreference jobPreference;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'uid': uid,
    'name': name,
    'email': email,
    'phone': phone,
    'gender': gender,
    'dob': dob,
    'currentRole': currentRole,
    'skills': skills,
    'education': education.map((EducationEntry item) => item.toJson()).toList(),
    'experience':
        experience.map((ExperienceEntry item) => item.toJson()).toList(),
    'certifications':
        certifications
            .map((CertificationEntry item) => item.toJson())
            .toList(),
    'resumePath': resumePath,
    'profileImagePath': profileImagePath,
    'bannerImagePath': bannerImagePath,
    'preferredJobCategory': preferredJobCategory,
    'location': location,
    'currentAddress': currentAddress,
    'aboutMe': aboutMe,
    'currentJobTitle': currentJobTitle,
    'companyName': companyName,
    'totalExperience': totalExperience,
    'currentSalary': currentSalary,
    'expectedSalary': expectedSalary,
    'noticePeriod': noticePeriod,
    'preferredShift': preferredShift,
    'workType': workType,
    'isVerified': isVerified,
    'socialLinks': socialLinks.toJson(),
    'jobPreference': jobPreference.toJson(),
  };

  factory JobSeekerProfileDetailModel.fromJson(Map<String, dynamic> json) =>
      JobSeekerProfileDetailModel(
        uid: json['uid'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        dob: json['dob'] as String? ?? '',
        currentRole: json['currentRole'] as String? ?? '',
        skills: List<String>.from(json['skills'] as List<dynamic>? ?? <dynamic>[]),
        education:
            (json['education'] as List<dynamic>? ?? <dynamic>[])
                .map(
                  (dynamic item) => EducationEntry.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        experience:
            (json['experience'] as List<dynamic>? ?? <dynamic>[])
                .map(
                  (dynamic item) => ExperienceEntry.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        certifications:
            (json['certifications'] as List<dynamic>? ?? <dynamic>[])
                .map(
                  (dynamic item) => CertificationEntry.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ),
                )
                .toList(),
        resumePath: json['resumePath'] as String? ?? '',
        profileImagePath: json['profileImagePath'] as String? ?? '',
        bannerImagePath: json['bannerImagePath'] as String? ?? '',
        preferredJobCategory: json['preferredJobCategory'] as String? ?? '',
        location: json['location'] as String? ?? '',
        currentAddress: json['currentAddress'] as String? ?? '',
        aboutMe: json['aboutMe'] as String? ?? '',
        currentJobTitle: json['currentJobTitle'] as String? ?? '',
        companyName: json['companyName'] as String? ?? '',
        totalExperience: json['totalExperience'] as String? ?? '',
        currentSalary: json['currentSalary'] as String? ?? '',
        expectedSalary: json['expectedSalary'] as String? ?? '',
        noticePeriod: json['noticePeriod'] as String? ?? '',
        preferredShift: json['preferredShift'] as String? ?? '',
        workType: json['workType'] as String? ?? '',
        isVerified: json['isVerified'] as bool? ?? false,
        socialLinks: SocialLinks.fromJson(
          Map<String, dynamic>.from(
            json['socialLinks'] as Map<dynamic, dynamic>? ?? <String, dynamic>{},
          ),
        ),
        jobPreference: JobPreference.fromJson(
          Map<String, dynamic>.from(
            json['jobPreference'] as Map<dynamic, dynamic>? ??
                <String, dynamic>{},
          ),
        ),
      );

  factory JobSeekerProfileDetailModel.empty() => JobSeekerProfileDetailModel(
    uid: '',
    name: '',
    email: '',
    phone: '',
    gender: '',
    dob: '',
    currentRole: 'Job Seeker',
    skills: <String>[],
    education: <EducationEntry>[],
    experience: <ExperienceEntry>[],
    certifications: <CertificationEntry>[],
    resumePath: '',
    profileImagePath: '',
    bannerImagePath: '',
    preferredJobCategory: '',
    location: '',
    currentAddress: '',
    aboutMe: '',
    currentJobTitle: '',
    companyName: '',
    totalExperience: '',
    currentSalary: '',
    expectedSalary: '',
    noticePeriod: '',
    preferredShift: '',
    workType: '',
    isVerified: false,
    socialLinks: SocialLinks.empty(),
    jobPreference: JobPreference.empty(),
  );
}
