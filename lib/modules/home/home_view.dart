import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import 'jobs_list_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(JobsListController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الفرص المتاحة'),
        actions: [
          Builder(builder: (context) {
            final role =
                Get.find<SessionService>().current.value?['role']?.toString() ??
                    '';
            if (role != 'admin') return const SizedBox.shrink();
            return IconButton(
              tooltip: 'الإدارة',
              onPressed: () => Get.toNamed('/admin'),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            );
          }),
          Builder(builder: (context) {
            final role =
                Get.find<SessionService>().current.value?['role']?.toString() ??
                    '';
            if (role != 'employer') return const SizedBox.shrink();
            return IconButton(
              tooltip: 'لوحتي',
              onPressed: () => Get.toNamed('/employer'),
              icon: const Icon(Icons.dashboard_customize_outlined),
            );
          }),
          IconButton(
            tooltip: 'ملفي',
            onPressed: () => Get.toNamed('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: 'طلباتي',
            onPressed: () => Get.toNamed('/applications'),
            icon: const Icon(Icons.assignment_turned_in_outlined),
          ),
          IconButton(
            tooltip: 'تصفية',
            onPressed: () => _openFilters(context, c),
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: c.q,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => c.fetch(reset: true),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مسمى وظيفي أو مهارة…',
                      prefixIcon: const Icon(Icons.search),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'بحث',
                  onPressed: () => c.fetch(reset: true),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),

          // شرائح سريعة (اختياري)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                Obx(() => FilterChip(
                      label: const Text('عن بُعد'),
                      selected: c.remote.value == true,
                      onSelected: (v) => c.remote.value = v ? true : null,
                    )),
                Obx(() => FilterChip(
                      label: const Text('مدفوع'),
                      selected: c.paid.value == true,
                      onSelected: (v) => c.paid.value = v ? true : null,
                    )),
                Obx(() => FilterChip(
                      label: const Text('تدريب'),
                      selected: c.type.value == 'internship',
                      onSelected: (v) => c.type.value = v ? 'internship' : null,
                    )),
                Obx(() => FilterChip(
                      label: const Text('وظيفة مبتدئة'),
                      selected: c.type.value == 'entry',
                      onSelected: (v) => c.type.value = v ? 'entry' : null,
                    )),
                TextButton(
                  onPressed: c.clearFilters,
                  child: const Text('مسح الكل'),
                ),
                ElevatedButton(
                  onPressed: () => c.applyFilters(),
                  child: const Text('تطبيق'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // القائمة + سحب للتحديث
          Expanded(
            child: Obx(() {
              if (c.items.isEmpty && c.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: c.refreshList,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.work_outline, size: 56, color: Colors.grey),
                      SizedBox(height: 8),
                      Center(child: Text('لا توجد نتائج حالياً')),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: c.refreshList,
                child: ListView.builder(
                  controller: c.scroll,
                  itemCount: c.items.length + 1,
                  itemBuilder: (_, i) {
                    if (i == c.items.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: c.hasMore.value
                              ? const CircularProgressIndicator()
                              : const Text('تم عرض كل النتائج'),
                        ),
                      );
                    }
                    final m = c.items[i];
                    return _JobCard(
                      item: m,
                      onTap: () =>
                          Get.toNamed('/job', arguments: {'id': m['id']}),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => c.fetch(reset: true),
        label: const Text('تحديث'),
        icon: const Icon(Icons.refresh),
      ),
    );
  }

  void _openFilters(BuildContext context, JobsListController c) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => Obx(() => Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                top: 12,
                left: 16,
                right: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('التصفية',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),

                // Remote
                Row(
                  children: [
                    const Text('عن بُعد'),
                    const Spacer(),
                    Switch(
                      value: c.remote.value == true,
                      onChanged: (v) => c.remote.value = v ? true : null,
                    ),
                  ],
                ),

                // Paid
                Row(
                  children: [
                    const Text('مدفوع'),
                    const Spacer(),
                    Switch(
                      value: c.paid.value == true,
                      onChanged: (v) => c.paid.value = v ? true : null,
                    ),
                  ],
                ),

                // Type
                Row(
                  children: [
                    const Text('النوع'),
                    const Spacer(),
                    DropdownButton<String>(
                      value: c.type.value,
                      hint: const Text('الكل'),
                      items: const [
                        DropdownMenuItem(
                            value: 'internship', child: Text('تدريب')),
                        DropdownMenuItem(
                            value: 'entry', child: Text('وظيفة مبتدئة')),
                      ],
                      onChanged: (v) => c.type.value = v,
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: c.clearFilters,
                        child: const Text('مسح'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          c.applyFilters();
                          Get.back();
                        },
                        child: const Text('تطبيق'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          )),
    );
  }
}

class _JobCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback? onTap;
  const _JobCard({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final title = (item['title'] ?? 'فرصة').toString();
    final company = (item['company'] ?? item['employer_name'] ?? '').toString();
    final location = (item['location'] ?? 'غير محدد').toString();
    final remote = (item['remote'] == true || item['remote'] == 1);
    final paid = (item['paid'] == true || item['paid'] == 1);
    final type = (item['type'] ?? '').toString(); // internship | entry

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      child: ListTile(
        onTap: onTap,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (company.isNotEmpty) Text(company),
            Text(location),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: -8,
              children: [
                if (remote)
                  const _Badge(icon: Icons.wifi_tethering, label: 'عن بُعد'),
                if (paid)
                  const _Badge(icon: Icons.payments_outlined, label: 'مدفوع'),
                if (type == 'internship')
                  const _Badge(icon: Icons.school_outlined, label: 'تدريب'),
                if (type == 'entry')
                  const _Badge(
                      icon: Icons.rocket_launch_outlined, label: 'مبتدئة'),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_left), // RTL
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Badge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6),
    );
  }
}
