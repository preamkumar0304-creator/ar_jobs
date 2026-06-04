class ApplicantModel {
  ApplicantModel({
    required this.id,
    required this.name,
    required this.title,
    required this.experience,
    required this.location,
    required this.email,
    required this.phone,
    required this.skills,
    required this.resumePath,
    this.status = 'Applied',
  });

  final String id;
  final String name;
  final String title;
  final String experience;
  final String location;
  final String email;
  final String phone;
  final List<String> skills;
  final String resumePath;
  String status;
}
