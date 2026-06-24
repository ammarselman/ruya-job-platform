import 'package:cvapp/core/session/session_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'profile_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ProfileController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              await SessionService().clear();
              Get.toNamed('/login-glass');
            },
            icon: const Icon(Icons.logout),
          ),
          IconButton(
            tooltip: 'الخصوصية',
            onPressed: () => Get.toNamed('/privacy'),
            icon: const Icon(Icons.privacy_tip_outlined),
          ),
        ],
      ),
      body: Obx(() {
        if (c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Form(
          key: c.formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              // الاسم
              TextFormField(
                controller: c.name,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'الاسم مطلوب';
                  if (v.trim().length < 2) return 'الاسم قصير جداً';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // البريد
              TextFormField(
                controller: c.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'البريد مطلوب';
                  final s = v.trim();
                  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
                  if (!ok) return 'بريد غير صالح';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // الهاتف
              TextFormField(
                controller: c.phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // التعليم
              TextFormField(
                controller: c.education,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'التعليم',
                  hintText: 'الدرجة/الجامعة/السنة…',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // المهارات (Chips)
              Text('المهارات',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: -8,
                children: [
                  for (final s in c.skills)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Chip(
                        label: Text(s),
                        onDeleted: () => c.removeSkill(s),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: c.skillInput,
                      decoration: const InputDecoration(
                        hintText: 'أضف مهارة ثم اضغط +',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => c.addSkillFromInput(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 56, height: 48, // حجم منطقي للزر ✔️
                    child: ElevatedButton(
                      onPressed: c.addSkillFromInput,
                      child: const Text('+'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // CV
              Text('السيرة الذاتية (PDF)',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Obx(() {
                final url = c.cvUrl.value;
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: c.uploading.value ? null : c.pickAndUploadCv,
                        icon: c.uploading.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload_file),
                        label: const Text('رفع/تحديث CV'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (url != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.tryParse(url);
                            if (uri != null && await canLaunchUrl(uri)) {
                              await launchUrl(uri,
                                  mode: LaunchMode.inAppWebView);
                            } else {
                              Get.snackbar('تنبيه', 'رابط غير صالح',
                                  snackPosition: SnackPosition.BOTTOM);
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('فتح CV'),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 16),
              Text('توليد CV تلقائيًا (PDF)',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Obx(() {
                return Row(
                  children: [
                    // زر التوليد
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: c.generating.value ? null : c.generateCv,
                        icon: c.generating.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.auto_awesome),
                        label: const Text('توليد CV'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // زر التنزيل (يُفَعَّل فقط عند وجود رابط)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (c.generatedCvUrl.value != null)
                            ? c.downloadGeneratedCv
                            : null,
                        icon: const Icon(Icons.download),
                        label: const Text('تنزيل PDF'),
                      ),
                    ),
                  ],
                );
              }),
// سطر حالة صغير اختياري
              Obx(() {
                final hasLink = c.generatedCvUrl.value != null;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    hasLink
                        ? 'جاهز للتنزيل.'
                        : 'سيظهر زر التنزيل بعد نجاح التوليد.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.black54),
                  ),
                );
              }),

              const SizedBox(height: 24),
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: c.saving.value ? null : c.save,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48), // ارتفاع فقط ✔️
                      ),
                      icon: c.saving.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: const Text('حفظ التغييرات'),
                    ),
                  )),
            ],
          ),
        );
      }),
    );
  }
}
