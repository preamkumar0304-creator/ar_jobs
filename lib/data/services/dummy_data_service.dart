import '../models/applicant_model.dart';
import '../models/application_model.dart';
import '../models/job_model.dart';
import '../models/subscription_plan_model.dart';

class DummyDataService {
  static List<JobModel> jobs() {
    return <JobModel>[
      JobModel(
        id: '1',
        title: 'Flutter Developer',
        company: 'TechNova Solutions',
        location: 'Coimbatore, Tamil Nadu',
        salaryRange: 'INR 25,000 - INR 40,000 / month',
        jobType: 'Full Time',
        description:
            'Build and maintain high-quality Flutter applications with responsive UI and clean architecture.',
        skills: <String>['Flutter', 'Dart', 'REST API', 'Firebase'],
        isCompanyVerified: true,
        isNew: true,
      ),
      JobModel(
        id: '2',
        title: 'Android Developer',
        company: 'OctaSoft Technologies',
        location: 'Chennai, Tamil Nadu',
        salaryRange: 'INR 22,000 - INR 36,000 / month',
        jobType: 'Full Time',
        description:
            'Develop Android apps and collaborate with backend and QA teams.',
        skills: <String>['Kotlin', 'Android SDK', 'Room'],
      ),
      JobModel(
        id: '3',
        title: 'Web Developer',
        company: 'Brainybeam IT',
        location: 'Bengaluru, Karnataka',
        salaryRange: 'INR 30,000 - INR 50,000 / month',
        jobType: 'Hybrid',
        description: 'Create modern web products and internal dashboards.',
        skills: <String>['React', 'Node.js', 'SQL'],
      ),
      JobModel(
        id: '4',
        title: 'UI/UX Designer',
        company: 'Pixel Studio',
        location: 'Chennai, Tamil Nadu',
        salaryRange: 'INR 20,000 - INR 35,000 / month',
        jobType: 'On-site',
        description: 'Design user-centric mobile and web interfaces.',
        skills: <String>['Figma', 'Wireframing', 'Prototyping'],
      ),
    ];
  }

  static List<JobModel> employerJobs() {
    return <JobModel>[
      JobModel(
        id: 'e1',
        title: 'Senior Flutter Engineer',
        company: 'TechNova Solutions',
        location: 'Bengaluru, Karnataka',
        salaryRange: 'INR 12,00,000 - INR 18,00,000 / year',
        jobType: 'Full-time',
        roleCategory: 'Mobile Development',
        experienceRequired: '3-5 years',
        vacancies: 3,
        salaryMin: 1200000,
        salaryMax: 1800000,
        skills: <String>['Flutter', 'Dart', 'GetX'],
        description: 'Build and scale cross-platform mobile products.',
        responsibilities:
            'Own modules, mentor junior developers, collaborate with product.',
        requirements:
            'Strong Flutter fundamentals and production app experience.',
        status: 'Active',
        isCompanyVerified: true,
      ),
      JobModel(
        id: 'e2',
        title: 'Talent Acquisition Specialist',
        company: 'TechNova Solutions',
        location: 'Chennai, Tamil Nadu',
        salaryRange: 'INR 5,00,000 - INR 7,00,000 / year',
        jobType: 'Full-time',
        roleCategory: 'Human Resources',
        experienceRequired: '1-2 years',
        vacancies: 1,
        salaryMin: 500000,
        salaryMax: 700000,
        skills: <String>['Recruitment', 'ATS', 'Communication'],
        description: 'Manage hiring pipeline and stakeholder communication.',
        responsibilities: 'Screen candidates and coordinate interview cycles.',
        requirements: 'HR background with recruiting track record.',
        status: 'Paused',
        isCompanyVerified: true,
      ),
    ];
  }

  static List<SubscriptionPlanModel> plans() {
    return <SubscriptionPlanModel>[
      SubscriptionPlanModel(
        id: 'basic',
        name: 'Basic',
        price: 199,
        applyLimit: 5,
        description: 'INR 199 - 5 applies',
      ),
      SubscriptionPlanModel(
        id: 'standard',
        name: 'Standard',
        price: 499,
        applyLimit: 20,
        description: 'INR 499 - 20 applies',
      ),
      SubscriptionPlanModel(
        id: 'premium',
        name: 'Premium',
        price: 999,
        applyLimit: -1,
        description: 'INR 999 - Unlimited applies',
      ),
    ];
  }

  static List<SubscriptionPlanModel> employerPlans() {
    return <SubscriptionPlanModel>[
      SubscriptionPlanModel(
        id: 'employer_starter',
        name: 'Starter',
        price: 499,
        applyLimit: 5,
        description: 'INR 499 - Post 5 jobs',
      ),
      SubscriptionPlanModel(
        id: 'employer_growth',
        name: 'Growth',
        price: 999,
        applyLimit: 20,
        description: 'INR 999 - Post 20 jobs',
      ),
      SubscriptionPlanModel(
        id: 'employer_premium',
        name: 'Premium',
        price: 1999,
        applyLimit: -1,
        description: 'INR 1999 - Unlimited jobs + priority listing',
      ),
    ];
  }

  static List<ApplicantModel> applicants() {
    return <ApplicantModel>[
      ApplicantModel(
        id: 'a1',
        name: 'Arun Kumar',
        title: 'Flutter Developer',
        experience: '2+ Years',
        location: 'Coimbatore, Tamil Nadu',
        email: 'arun.kumar@mail.com',
        phone: '+91 98765 43210',
        skills: <String>['Flutter', 'Dart', 'REST API', 'Firebase'],
        resumePath: 'Arun_Kumar_Resume.pdf',
      ),
      ApplicantModel(
        id: 'a2',
        name: 'Priya Nair',
        title: 'UI/UX Designer',
        experience: '3+ Years',
        location: 'Chennai, Tamil Nadu',
        email: 'priya.nair@mail.com',
        phone: '+91 97865 43210',
        skills: <String>['Figma', 'Design System', 'Prototype'],
        resumePath: 'Priya_Nair_Resume.pdf',
        status: 'Rejected',
      ),
      ApplicantModel(
        id: 'a3',
        name: 'Rohit S',
        title: 'Android Developer',
        experience: '1+ Year',
        location: 'Bengaluru, Karnataka',
        email: 'rohit.s@mail.com',
        phone: '+91 98761 23456',
        skills: <String>['Kotlin', 'Room', 'MVVM'],
        resumePath: 'Rohit_S_Resume.pdf',
        status: 'Shortlisted',
      ),
    ];
  }

  static List<String> notifications() => <String>[
    'Interview scheduled on 17 May 2026 at 11:00 AM',
    'Application shortlisted for Flutter Developer',
    'New job match found in Chennai',
    'Your profile strength increased to 85%',
  ];

  static List<Map<String, String>> messages() => <Map<String, String>>[
    <String, String>{
      'from': 'hr',
      'text': 'Hi Arun, your profile looks good. Are you free on Friday?',
      'time': '10:30 AM',
    },
    <String, String>{
      'from': 'me',
      'text': 'Yes, I am available. Thank you.',
      'time': '10:34 AM',
    },
  ];

  static List<ApplicationModel> applications() => <ApplicationModel>[
    ApplicationModel(
      jobId: '1',
      jobTitle: 'Flutter Developer',
      company: 'TechNova Solutions',
      appliedAt: DateTime(2026, 5, 1),
      status: ApplicationStatus.applied,
      resumePath: 'Arun_Kumar_Resume.pdf',
      coverLetter: 'Excited to contribute to mobile app delivery.',
    ),
    ApplicationModel(
      jobId: '3',
      jobTitle: 'Web Developer',
      company: 'Brainybeam IT',
      appliedAt: DateTime(2026, 4, 28),
      status: ApplicationStatus.shortlisted,
      resumePath: 'Arun_Kumar_Resume.pdf',
      coverLetter: 'Strong frontend and API integration skills.',
    ),
    ApplicationModel(
      jobId: '2',
      jobTitle: 'Android Developer',
      company: 'OctaSoft Technologies',
      appliedAt: DateTime(2026, 4, 22),
      status: ApplicationStatus.interview,
      resumePath: 'Arun_Kumar_Resume.pdf',
      coverLetter: 'Available for interview this week.',
    ),
    ApplicationModel(
      jobId: '4',
      jobTitle: 'UI/UX Designer',
      company: 'Pixel Studio',
      appliedAt: DateTime(2026, 4, 15),
      status: ApplicationStatus.rejected,
      resumePath: 'Arun_Kumar_Resume.pdf',
      coverLetter: 'Focused on clean and user-friendly layouts.',
    ),
  ];
}
