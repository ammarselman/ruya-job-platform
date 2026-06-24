import 'package:cvapp/core/routes/app_routes.dart';
import 'package:cvapp/core/session/session_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'employer_jobs_controller.dart';

class EmployerJobsView extends StatelessWidget {
  const EmployerJobsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(EmployerJobsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('إعلاناتي'),
        actions: [
          IconButton(
            tooltip: 'إنشاء إعلان',
            onPressed: () async {
              final ok = await Get.toNamed('/employer/job-form');
              if (ok == true) {
                c.fetch(reset: true); // ← ينعكس فورًا في القائمة
              }
            },
            icon: const Icon(Icons.add),
          ),
          IconButton(
              onPressed: () {
                SessionService().clear();
                Get.toNamed(AppRoutes.loginGlass);
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      body: Obx(() {
        if (c.items.isEmpty && c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.refreshList,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: _SearchBar(controller: c),
                ),
                const SizedBox(height: 120),
                const Icon(Icons.campaign_outlined,
                    size: 56, color: Colors.grey),
                const SizedBox(height: 8),
                const Center(child: Text('لا توجد إعلانات بعد')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refreshList,
          child: ListView.builder(
            controller: c.scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: c.items.length + 2,
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _SearchBar(controller: c),
                );
              }
              if (i == c.items.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('تم عرض كل الإعلانات'),
                  ),
                );
              }
              print(c.items);
              final m = c.items[i - 1];
              print(m);
              final id = int.tryParse('${m['id']}') ?? 0;
              final title = (m['title'] ?? 'فرصة').toString();
              final location = (m['location'] ?? 'غير محدد').toString();
              final published = m['published'] == 1 || m['published'] == true;
              final createdAt = (m['created_at'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(location),
                      if (createdAt.isNotEmpty)
                        Text('منذ: $createdAt',
                            style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  leading: Switch(
                    value: published,
                    onChanged: (v) => c.togglePublish(id, v),
                  ),
                  trailing: Wrap(
                    spacing: 2,
                    children: [
                      IconButton(
                        tooltip: 'المتقدمون',
                        onPressed: () => Get.toNamed('/employer/applicants',
                            arguments: {'jobId': id}),
                        icon: const Icon(Icons.group_outlined),
                      ),
                      IconButton(
                        tooltip: 'تعديل',
                        onPressed: () async {
                          final ok = await Get.toNamed(
                            '/employer/job-form',
                            arguments: {'id': id},
                          );
                          print(ok);
                          if (ok == true) {
                            c.fetch(reset: true);
                          }
                        },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'حذف',
                        onPressed: () => c.deleteJob(id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final EmployerJobsController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.q,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => controller.fetch(reset: true),
            decoration: InputDecoration(
              hintText: 'ابحث في عناوين الإعلانات…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () => controller.fetch(reset: true),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 48), // عرض finite بدلاً من Infinity
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('بحث'),
          ),
        ),
      ],
    );
  }
}
