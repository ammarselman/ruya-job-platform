import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'job_form_controller.dart';

class JobFormView extends StatelessWidget {
  const JobFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(JobFormController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(c.jobId == null ? 'إعلان جديد' : 'تعديل الإعلان'),
      ),

      // زر حفظ ثابت بأسفل الشاشة
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Obx(() => SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: c.saving.value ? null : c.submit,
                  icon: c.saving.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save_outlined),
                  label:
                      Text(c.jobId == null ? 'إنشاء الإعلان' : 'حفظ التعديلات'),
                ),
              )),
        ),
      ),

      body: Form(
        key: c.formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            // بطاقة البيانات الأساسية
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: c.title,
                      decoration: const InputDecoration(
                        labelText: 'العنوان',
                        hintText: 'مثال: مطوّر Flutter (حديث التخرج)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'العنوان مطلوب';
                        }
                        if (v.trim().length < 4) return 'العنوان قصير جداً';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: c.company, // <-- جديد
                      decoration: const InputDecoration(
                        labelText: 'الشركة',
                        hintText: 'اسم الشركة/الجهة',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'اسم الشركة مطلوب'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: c.location,
                      decoration: const InputDecoration(
                        labelText: 'الموقع (مدينة/دولة)',
                        hintText: 'مثال: الرياض، السعودية',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // بطاقة الوصف
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  controller: c.description,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'الوصف',
                    hintText: 'المهام المطلوبة، المهارات، المزايا...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'الوصف مطلوب' : null,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // بطاقة الخيارات
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // النوع
                    DropdownButtonFormField<String>(
                      value: c.type.value,
                      decoration: const InputDecoration(
                        labelText: 'النوع',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'internship', child: Text('تدريب')),
                        DropdownMenuItem(
                            value: 'entry', child: Text('وظيفة مبتدئة')),
                      ],
                      onChanged: (v) => c.type.value = v,
                    ),
                    const SizedBox(height: 12),

                    // مدفوع / عن بُعد
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() => SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('مدفوع'),
                                value: c.paid.value,
                                onChanged: (v) => c.paid.value = v,
                              )),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Obx(() => SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('عن بُعد'),
                                value: c.remote.value,
                                onChanged: (v) => c.remote.value = v,
                              )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
