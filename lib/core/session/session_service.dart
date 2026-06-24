import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SessionService extends GetxService {
  final _box = GetStorage();
  final current = Rxn<Map<String, dynamic>>();

  static const _kUser = 'current_user';

  @override
  void onInit() {
    super.onInit();
    final raw = _box.read<String>(_kUser);
    if (raw != null) {
      try {
        current.value = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
  }

  bool get isLoggedIn => current.value != null;

  Future<void> setCurrent(Map<String, dynamic> user) async {
    current.value = user;
    await _box.write(_kUser, json.encode(user));
  }

  Future<void> clear() async {
    current.value = null;
    await _box.remove(_kUser);
  }
}
