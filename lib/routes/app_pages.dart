import 'package:get/get.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/role_selection_screen.dart';
import '../features/employer/screens/applicant_detail_screen.dart';
import '../features/employer/screens/applicants_list_screen.dart';
import '../features/employer/screens/company_profile.dart';
import '../features/employer/screens/company_setup_screen.dart';
import '../features/employer/screens/employer_shell.dart';
import '../features/employer/screens/employer_subscription_screen.dart';
import '../features/employer/screens/employer_metric_details_screen.dart'
    as employer_metric_details;
import '../features/employer/screens/employer_job_detail_screen.dart';
import '../features/employer/screens/job_description_screen.dart';
import '../features/employer/screens/post_job_screen.dart';
import '../features/job_seeker/screens/apply_job_screen.dart';
import '../features/job_seeker/screens/chat_screen.dart';
import '../features/job_seeker/screens/edit_profile_screen.dart';
import '../features/job_seeker/screens/job_detail_screen.dart';
import '../features/job_seeker/screens/job_filter_screen.dart';
import '../features/job_seeker/screens/job_listing_screen.dart';
import '../features/job_seeker/screens/job_seeker_shell.dart';
import '../features/job_seeker/screens/notifications_screen.dart';
import '../features/job_seeker/screens/profile_settings_screen.dart';
import '../features/job_seeker/screens/profile_setup_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/onboarding/screens/splash_screen.dart';
import '../features/subscription/screens/subscription_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => OnboardingScreen()),
    GetPage(name: AppRoutes.roleSelection, page: () => RoleSelectionScreen()),
    GetPage(name: AppRoutes.login, page: () => LoginScreen()),

    GetPage(name: AppRoutes.profileSetup, page: () => ProfileSetupScreen()),
    GetPage(name: AppRoutes.jobSeekerShell, page: () => const JobSeekerShell()),
    GetPage(name: AppRoutes.jobListing, page: () => JobListingScreen()),
    GetPage(name: AppRoutes.jobDetail, page: () => JobDetailScreen()),
    GetPage(
      name: AppRoutes.subscription,
      page: () => const SubscriptionScreen(),
    ),
    GetPage(name: AppRoutes.applyJob, page: () => const ApplyJobScreen()),
    GetPage(name: AppRoutes.chat, page: () => const ChatScreen()),
    GetPage(name: AppRoutes.notifications, page: () => NotificationsScreen()),
    GetPage(name: AppRoutes.seekerProfile, page: () => ProfileSettingsScreen()),
    GetPage(name: AppRoutes.editProfile, page: () => EditProfileScreen()),
    GetPage(name: AppRoutes.jobFilters, page: () => JobFilterScreen()),

    GetPage(name: AppRoutes.companySetup, page: () => CompanySetupScreen()),
    GetPage(name: AppRoutes.employerShell, page: () => const EmployerShell()),
    GetPage(
      name: AppRoutes.employerSubscription,
      page: () => const EmployerSubscriptionScreen(),
    ),
    GetPage(
      name: AppRoutes.companyPublicProfile,
      page: () => CompanyPublicProfileScreen(),
    ),
    GetPage(name: AppRoutes.postJob, page: () => const PostJobScreen()),
    GetPage(
      name: AppRoutes.employerMetricDetails,
      page: () => employer_metric_details.EmployerMetricDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.employerJobDetail,
      page: () => const EmployerJobDetailScreen(),
    ),
    GetPage(name: AppRoutes.jobDescription, page: () => JobDescriptionScreen()),
    GetPage(name: AppRoutes.applicants, page: () => ApplicantsListScreen()),
    GetPage(
      name: AppRoutes.applicantDetail,
      page: () => ApplicantDetailScreen(),
    ),
  ];
}


