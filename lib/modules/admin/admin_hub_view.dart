import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/routes/app_routes.dart';
import '../../core/session/session_service.dart';

class AdminHubView extends StatelessWidget {
  const AdminHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final role =
        Get.find<SessionService>().current.value?['role']?.toString() ?? '';
    if (role != 'admin') {
      Future.microtask(() {
        Get.snackbar('تنبيه', 'هذه الشاشة للمشرفين فقط',
            snackPosition: SnackPosition.BOTTOM);
        Get.back();
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة'),
        actions: [
          IconButton(
              onPressed: () {
                SessionService().clear();
                Get.toNamed(AppRoutes.loginGlass);
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: const Text('طابور التحقق'),
              subtitle: const Text('مراجعة الإعلانات قبل نشرها'),
              onTap: () => Get.toNamed('/admin/verify'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.report_gmailerrorred_outlined),
              title: const Text('البلاغات'),
              subtitle: const Text('تقارير المستخدمين ومعالجتها'),
              onTap: () => Get.toNamed('/admin/reports'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield_rounded),
              title: const Text('طلبات الخصوصية'),
              subtitle: const Text('تنزيل/حذف بيانات المستخدمين'),
              onTap: () => Get.toNamed('/admin/privacy'),
            ),
          ),
        ],
      ),
    );
  }
}
