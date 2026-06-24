import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/jobs_api.dart';
import '../../data/api/applications_api.dart';

class JobDetailsController extends GetxController {
  final JobsApi jobsApi = Get.find<JobsApi>();
  final ApplicationsApi appsApi = Get.find<ApplicationsApi>();
  final SessionService session = Get.find<SessionService>();

  late final int jobId;

  final loading = false.obs;
  final applying = false.obs;
  final data = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    // نستقبل jobId عبر arguments: {'id': 123}
    final args = Get.arguments;
    jobId = (args is Map && args['id'] != null)
        ? int.tryParse('${args['id']}') ?? 0
        : 0;
    if (jobId == 0) {
      Get.back();
      return;
    }
    fetch();
  }

  Future<void> fetch() async {
    loading.value = true;
    try {
      final res = await jobsApi.details(jobId);
      if (res['status'] == 200) {
        final m = (res['data'] ?? res['job'] ?? res) as Map<String, dynamic>;
        data.value = m;
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  Future<bool> apply({String? cvUrl, String? coverLetter}) async {
    applying.value = true;
    try {
      final userId = session.current.value?['id'] is int
          ? session.current.value!['id'] as int
          : int.tryParse('${session.current.value?['id']}');
      final res = await appsApi.apply(
        jobId: jobId,
        userId: userId, // إن لم يحتجه الباك سيُتجاهَل
        cvUrl: cvUrl,
        coverLetter: coverLetter,
      );
      if (res['status'] == 201 || res['status'] == 200) {
        Get.snackbar('تم', 'تم إرسال طلبك بنجاح',
            snackPosition: SnackPosition.BOTTOM);
        return true;
      } else {
        Get.snackbar(
            'فشل التقديم', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      applying.value = false;
    }
  }

  List<String> get images {
    final raw = data.value?['images'];
    if (raw is List) {
      return raw.whereType<String>().where((u) => u.trim().isNotEmpty).toList();
    }
    return const [];
  }

  List<Map<String, String>> get extraLinks {
    final out = <Map<String, String>>[];
    void addIf(String? label, String? url) {
      if (url != null && url.trim().isNotEmpty) {
        out.add({'label': label ?? url, 'url': url});
      }
    }

    final m = data.value ?? {};
    addIf('الموقع الرسمي', (m['website'] ?? m['company_website'])?.toString());
    addIf('رابط التقديم', (m['apply_url'] ?? m['application_url'])?.toString());

    final raw = m['links'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          final label = e['label']?.toString();
          final url = e['url']?.toString();
          if (url != null && url.trim().isNotEmpty) {
            out.add({
              'label': (label == null || label.isEmpty) ? url : label,
              'url': url
            });
          }
        }
      }
    }
    return out;
  }

  double? get lat {
    final v = data.value?['latitude'];
    if (v is num) return v.toDouble();
    return double.tryParse('${v ?? ''}');
  }

  double? get lng {
    final v = data.value?['longitude'];
    if (v is num) return v.toDouble();
    return double.tryParse('${v ?? ''}');
  }
}
