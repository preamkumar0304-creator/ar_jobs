class CompanyProfileModel {
  CompanyProfileModel({
    required this.companyName,
    required this.companyLogoPath,
    required this.industryType,
    required this.companyType,
    required this.yearOfEstablishment,
    required this.employeeCount,
    required this.annualRevenue,
    required this.website,
    required this.description,
    required this.headOfficeCity,
    required this.hrName,
    required this.hrEmail,
    required this.hrPhone,
    required this.gstNumber,
    required this.cinNumber,
    required this.workType,
    required this.benefits,
    required this.officeImagePaths,
  });

  final String companyName;
  final String companyLogoPath;
  final String industryType;
  final String companyType;
  final String yearOfEstablishment;
  final String employeeCount;
  final String annualRevenue;
  final String website;
  final String description;
  final String headOfficeCity;
  final String hrName;
  final String hrEmail;
  final String hrPhone;
  final String gstNumber;
  final String cinNumber;
  final String workType;
  final List<String> benefits;
  final List<String> officeImagePaths;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'companyName': companyName,
    'companyLogoPath': companyLogoPath,
    'industryType': industryType,
    'companyType': companyType,
    'yearOfEstablishment': yearOfEstablishment,
    'employeeCount': employeeCount,
    'annualRevenue': annualRevenue,
    'website': website,
    'description': description,
    'headOfficeCity': headOfficeCity,
    'hrName': hrName,
    'hrEmail': hrEmail,
    'hrPhone': hrPhone,
    'gstNumber': gstNumber,
    'cinNumber': cinNumber,
    'workType': workType,
    'benefits': benefits,
    'officeImagePaths': officeImagePaths,
  };

  factory CompanyProfileModel.fromJson(Map<String, dynamic> json) =>
      CompanyProfileModel(
        companyName: json['companyName'] as String? ?? '',
        companyLogoPath: json['companyLogoPath'] as String? ?? '',
        industryType: json['industryType'] as String? ?? '',
        companyType: json['companyType'] as String? ?? '',
        yearOfEstablishment: json['yearOfEstablishment'] as String? ?? '',
        employeeCount: json['employeeCount'] as String? ?? '',
        annualRevenue: json['annualRevenue'] as String? ?? '',
        website: json['website'] as String? ?? '',
        description: json['description'] as String? ?? '',
        headOfficeCity: json['headOfficeCity'] as String? ?? '',
        hrName: json['hrName'] as String? ?? '',
        hrEmail: json['hrEmail'] as String? ?? '',
        hrPhone: json['hrPhone'] as String? ?? '',
        gstNumber: json['gstNumber'] as String? ?? '',
        cinNumber: json['cinNumber'] as String? ?? '',
        workType: json['workType'] as String? ?? '',
        benefits: List<String>.from(
          json['benefits'] as List<dynamic>? ?? <dynamic>[],
        ),
        officeImagePaths: List<String>.from(
          json['officeImagePaths'] as List<dynamic>? ?? <dynamic>[],
        ),
      );
}
