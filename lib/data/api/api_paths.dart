class ApiPath {
  //============auth===============
  static const String login = 'auth/login';
  static const String signup = 'auth/signup'; // جديد
  // Forgot Password flow
  static const String forgot = 'auth/forgot-password'; // يرسل كود إلى البريد
  static const String verifyOtp = 'auth/verify-otp'; // سنستخدمه في الخطوة 2
  static const String resetPassword =
      'auth/reset-password'; // سنستخدمه في الخطوة 3
  //==============user======================
//الفرص
  static const String jobsList = 'jobs';
  static String jobDetails(int id) => 'jobs/$id';

  // التقديم على فرصة
  static const String applications = 'applications';
  //Profile
  static const String profile = 'profile'; // GET/PUT
  static const String profileCv = 'profile'; // POST (رفع CV)
  //=================manger=============
  static const String employerJobs = 'employer/jobs';
  static String employerJobById(int id) => 'employer/jobs/$id';
  static String employerJobApplicants(int jobId) =>
      'employer/jobs/$jobId/applications';
  static String applicationById(int id) => 'applications/$id';
  static String applicationStatus(int id) =>
      'applications/$id/status'; // لتحديث الحالة

  // Admin - Verification Queue (وظائف تنتظر الموافقة)
  static const String adminVerifyQueue = 'admin/verify/queue';
  static String adminVerifyJob(int id) => 'admin/verify/jobs/$id'; // GET
  static String adminVerifyAction(int id) =>
      'admin/verify/jobs/$id/action'; // POST {approve|reject, note}

  // Admin - Reports/Flags
  static const String adminReports = 'admin/reports';
  static String adminReportById(int id) => 'admin/reports/$id'; // GET
  static String adminReportAction(int id) =>
      'admin/reports/$id/action'; // POST {resolve|dismiss|remove_content, note}
  // Privacy / Compliance
  static const String privacyRequests =
      'privacy/requests'; // GET/POST (user/admin)
  static String privacyRequestById(int id) => 'privacy/requests/$id'; // GET
  static String privacyRequestAction(int id) =>
      'privacy/requests/$id/action'; // POST {approve|deny|complete} (admin)
  static String privacyExportDownload(int requestId) =>
      'privacy/exports/$requestId/download'; // GET (ملف)
//=====================cv generate========================
}
