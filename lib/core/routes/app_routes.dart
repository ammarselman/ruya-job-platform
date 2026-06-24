import 'package:cvapp/core/bindings/initial_bindings.dart';
import 'package:cvapp/modules/auth/login_glass_view.dart';
import 'package:cvapp/modules/onboarding/onboarding_liquid_view.dart';
import 'package:get/get.dart';
import '../../modules/admin/admin_hub_view.dart';
import '../../modules/admin/privacy_requests_view.dart';
import '../../modules/admin/reports_view.dart';
import '../../modules/admin/verify_queue_view.dart';
import '../../modules/applications/applications_view.dart';
import '../../modules/auth/auth_bindings.dart';
import '../../modules/auth/forgot_password_email_view.dart';
import '../../modules/auth/signup_glass_view.dart';
import '../../modules/auth/verify_otp_view.dart';
import '../../modules/employer/employer_applicants_view.dart';
import '../../modules/employer/employer_jobs_view.dart';
import '../../modules/employer/job_form_view.dart';
import '../../modules/home/home_view.dart';
import '../../modules/home/job_details_view.dart';
import '../../modules/privacy/privacy_view.dart';
import '../../modules/profile/profile_view.dart';
import '../../modules/splash/splash_blink_view.dart';
import '../bindings/jobbinding.dart';

class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const loginGlass = '/login-glass';
  static const singupGlass = '/signup';
  static const home = '/home';

  static final pages = <GetPage>[
    GetPage(name: splash, page: () => const SplashBlinkView()),
    GetPage(name: onboarding, page: () => const OnboardingLiquidView()),
    GetPage(
        name: loginGlass,
        page: () => const LoginGlassView(),
        binding: AuthBindings()),
    GetPage(
        name: singupGlass,
        page: () => const SignupGlassView(),
        binding: AuthBindings()),
    GetPage(name: '/forgot', page: () => const ForgotPasswordEmailView()),
    GetPage(name: '/verify-otp', page: () => const VerifyOtpView()),
    GetPage(name: home, page: () => const HomeView(), binding: AuthBindings()),
    GetPage(
        name: '/job',
        page: () => const JobDetailsView(),
        binding: Jobbinding()),
    GetPage(name: '/applications', page: () => const ApplicationsView()),
    GetPage(name: '/profile', page: () => const ProfileView()),
    GetPage(name: '/employer', page: () => const EmployerJobsView()),
    GetPage(name: '/employer/job-form', page: () => const JobFormView()),
    GetPage(
        name: '/employer/applicants',
        page: () => const EmployerApplicantsView()),
    GetPage(name: '/admin', page: () => const AdminHubView()),
    GetPage(name: '/admin/verify', page: () => const VerifyQueueView()),
    GetPage(name: '/admin/reports', page: () => const ReportsView()),
    GetPage(name: '/privacy', page: () => const PrivacyView()), // للمستخدم
    GetPage(
        name: '/admin/privacy',
        page: () => const AdminPrivacyRequestsView()), // للأدمن
  ];
}
