class JobModel {
  JobModel({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.salaryRange,
    required this.jobType,
    required this.description,
    required this.skills,
    this.roleCategory = '',
    this.experienceRequired = '',
    this.vacancies = 1,
    this.salaryMin = 0,
    this.salaryMax = 0,
    this.responsibilities = '',
    this.requirements = '',
    this.status = 'Active',
    this.isDraft = false,
    this.isHighlighted = false,
    this.isCompanyVerified = false,
    this.isNew = false,
  });

  final String id;
  final String title;
  final String company;
  final String location;
  final String salaryRange;
  final String jobType;
  final String description;
  final List<String> skills;
  final String roleCategory;
  final String experienceRequired;
  final int vacancies;
  final int salaryMin;
  final int salaryMax;
  final String responsibilities;
  final String requirements;
  final String status;
  final bool isDraft;
  final bool isHighlighted;
  final bool isCompanyVerified;
  final bool isNew;

  bool get isActive => status == 'Active';
  bool get isPaused => status == 'Paused';
  bool get isClosed => status == 'Closed';

  JobModel copyWith({
    String? id,
    String? title,
    String? company,
    String? location,
    String? salaryRange,
    String? jobType,
    String? description,
    List<String>? skills,
    String? roleCategory,
    String? experienceRequired,
    int? vacancies,
    int? salaryMin,
    int? salaryMax,
    String? responsibilities,
    String? requirements,
    String? status,
    bool? isDraft,
    bool? isHighlighted,
    bool? isCompanyVerified,
    bool? isNew,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      location: location ?? this.location,
      salaryRange: salaryRange ?? this.salaryRange,
      jobType: jobType ?? this.jobType,
      description: description ?? this.description,
      skills: skills ?? this.skills,
      roleCategory: roleCategory ?? this.roleCategory,
      experienceRequired: experienceRequired ?? this.experienceRequired,
      vacancies: vacancies ?? this.vacancies,
      salaryMin: salaryMin ?? this.salaryMin,
      salaryMax: salaryMax ?? this.salaryMax,
      responsibilities: responsibilities ?? this.responsibilities,
      requirements: requirements ?? this.requirements,
      status: status ?? this.status,
      isDraft: isDraft ?? this.isDraft,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      isCompanyVerified: isCompanyVerified ?? this.isCompanyVerified,
      isNew: isNew ?? this.isNew,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'company': company,
    'location': location,
    'salaryRange': salaryRange,
    'jobType': jobType,
    'description': description,
    'skills': skills,
    'roleCategory': roleCategory,
    'experienceRequired': experienceRequired,
    'vacancies': vacancies,
    'salaryMin': salaryMin,
    'salaryMax': salaryMax,
    'responsibilities': responsibilities,
    'requirements': requirements,
    'status': status,
    'isDraft': isDraft,
    'isHighlighted': isHighlighted,
    'isCompanyVerified': isCompanyVerified,
    'isNew': isNew,
  };

  factory JobModel.fromJson(Map<String, dynamic> json) => JobModel(
    id: json['id'] as String,
    title: json['title'] as String,
    company: json['company'] as String,
    location: json['location'] as String,
    salaryRange: json['salaryRange'] as String,
    jobType: json['jobType'] as String,
    description: json['description'] as String,
    skills: List<String>.from(json['skills'] as List<dynamic>),
    roleCategory: json['roleCategory'] as String? ?? '',
    experienceRequired: json['experienceRequired'] as String? ?? '',
    vacancies: json['vacancies'] as int? ?? 1,
    salaryMin: json['salaryMin'] as int? ?? 0,
    salaryMax: json['salaryMax'] as int? ?? 0,
    responsibilities: json['responsibilities'] as String? ?? '',
    requirements: json['requirements'] as String? ?? '',
    status: json['status'] as String? ?? 'Active',
    isDraft: json['isDraft'] as bool? ?? false,
    isHighlighted: json['isHighlighted'] as bool? ?? false,
    isCompanyVerified: json['isCompanyVerified'] as bool? ?? false,
    isNew: json['isNew'] as bool? ?? false,
  );
}
