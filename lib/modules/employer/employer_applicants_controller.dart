import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/api/applications_api.dart';

class EmployerApplicantsController extends GetxController {
  final appsApi = Get.find<ApplicationsApi>();

  late final int jobId;

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final refreshing = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  final q = TextEditingController();
  final scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    jobId = (args is Map && args['jobId'] != null)
        ? int.tryParse('${args['jobId']}') ?? 0
        : 0;
    if (jobId == 0) {
      Get.back();
      return;
    }
    fetch(reset: true);
    scroll.addListener(_onScroll);
  }

  @override
  void onClose() {
    scroll.removeListener(_onScroll);
    scroll.dispose();
    q.dispose();
    super.onClose();
  }

  Future<void> fetch({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      hasMore.value = true;
      items.clear();
    }
    if (!hasMore.value || loading.value) return;

    loading.value = true;
    try {
      final res = await appsApi.listForJob(
          jobId: jobId, page: page.value, q: q.text.trim());
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['applications'] ?? []) as List;
        print(data);
        items.addAll(data.cast<Map<String, dynamic>>());
        final meta = res['meta'];
        if (meta is Map && meta.containsKey('hasMore')) {
          hasMore.value = meta['hasMore'] == true;
        } else {
          hasMore.value = data.length >= 10;
        }
        if (hasMore.value) page.value += 1;
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
      refreshing.value = false;
    }
  }

  Future<void> refreshList() async {
    refreshing.value = true;
    await fetch(reset: true);
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }

  String statusLabel(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'pending':
        return 'قيد المراجعة';
      case 'review':
        return 'تحت المراجعة';
      case 'interview':
        return 'مقابلة';
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return s.isEmpty ? 'غير محدد' : s;
    }
  }

  Color statusColor(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'pending':
      case 'review':
        return Colors.amber;
      case 'interview':
        return Colors.blue;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> changeStatus(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    final (status, note) =
        await _pickStatus(initial: item['status']?.toString());
    if (status == null) return;

    try {
      final res = await appsApi.updateStatus(
          applicationId: id, status: status, note: note);
      if (res['status'] == 200) {
        final idx = items.indexWhere((e) => '${e['id']}' == '$id');
        if (idx >= 0) items[idx]['status'] = status;
        Get.snackbar('تم', 'تم تحديث حالة الطلب',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar(
            'فشل التحديث', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<(String?, String?)> _pickStatus({String? initial}) async {
    final noteCtrl = TextEditingController();
    String? picked = initial;
    final result = await Get.dialog<(String?, String?)>(
      AlertDialog(
        title: const Text('تغيير الحالة'),
        content: StatefulBuilder(
          builder: (_, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: picked,
                items: const [
                  DropdownMenuItem(
                      value: 'pending', child: Text('قيد المراجعة')),
                  DropdownMenuItem(
                      value: 'review', child: Text('تحت المراجعة')),
                  DropdownMenuItem(value: 'interview', child: Text('مقابلة')),
                  DropdownMenuItem(value: 'accepted', child: Text('مقبول')),
                  DropdownMenuItem(value: 'rejected', child: Text('مرفوض')),
                ],
                onChanged: (v) => setState(() => picked = v),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: (null, null)),
              child: const Text('إلغاء')),
          ElevatedButton(
              onPressed: () => Get.back(result: (picked, noteCtrl.text.trim())),
              child: const Text('حفظ')),
        ],
      ),
    );
    return result ?? (null, null);
  }

  Future<void> openDetails(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;
    try {
      final res = await appsApi.details(id);
      if (res['status'] == 200) {
        final m =
            (res['data'] ?? res['application'] ?? res) as Map<String, dynamic>;
        _showDetailsDialog(m);
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _showDetailsDialog(Map<String, dynamic> m) {
    final user = (m['user'] ?? {}) as Map<String, dynamic>;
    final name = (user['name'] ?? m['applicant_name'] ?? '').toString();
    final email = (user['email'] ?? m['email'] ?? '').toString();
    final phone = (user['phone'] ?? '').toString();
    final cvUrl = (m['cv_url'] ?? m['cv'] ?? '').toString();
    final cover = (m['cover_letter'] ?? '').toString();
    final appliedAt = (m['created_at'] ?? m['applied_at'] ?? '').toString();

    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل المتقدم'),
        content: SizedBox(
          width: 480,
          child: ListView(
            shrinkWrap: true,
            children: [
              _tile('الاسم', name.isEmpty ? '—' : name),
              _tile('البريد', email.isEmpty ? '—' : email),
              if (phone.isNotEmpty) _tile('الهاتف', phone),
              if (appliedAt.isNotEmpty) _tile('تاريخ التقديم', appliedAt),
              if (cvUrl.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.picture_as_pdf),
                  title: const Text('السيرة الذاتية (فتح)'),
                  subtitle: Text(cvUrl),
                  onTap: () =>
                      Get.toNamed('/webview', arguments: {'url': cvUrl}),
                ),
              if (cover.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('رسالة التغطية'),
                  subtitle: Text(cover),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  ListTile _tile(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }
}
