import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service_new.dart';
import 'package:uuid/uuid.dart';

class OfflineAction {
  final String id, type;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  int retryCount = 0;

  OfflineAction({required this.id, required this.type, required this.data, required this.createdAt});

  Map<String, dynamic> toJson() => {'id': id, 'type': type, 'data': data, 'createdAt': createdAt.toIso8601String(), 'retryCount': retryCount};
  factory OfflineAction.fromJson(Map<String, dynamic> j) => OfflineAction(id: j['id'], type: j['type'], data: j['data'], createdAt: DateTime.parse(j['createdAt']))..retryCount = j['retryCount'] ?? 0;
}

class OfflineQueue {
  final List<OfflineAction> _queue = [];
  final FlutterSecureStorage secureStorage;

  OfflineQueue({required this.secureStorage});

  Future<void> addAction(String type, Map<String, dynamic> data) async {
    _queue.add(OfflineAction(id: const Uuid().v4(), type: type, data: data, createdAt: DateTime.now()));
    await _save();
    print('📝 Offline action: $type');
  }

  Future<int> syncWhenOnline(ApiService apiService) async {
    await _load();
    int synced = 0;
    List<String> done = [];

    for (var a in _queue) {
      try {
        if (a.type == 'booking') {
          await apiService.bookMeal(a.data['mealId']);
          synced++;
          done.add(a.id);
        } else if (a.type == 'redemption') {
          await apiService.redeemMeal(a.data['qrCode']);
          synced++;
          done.add(a.id);
        }
      } catch (e) {
        a.retryCount++;
      }
    }

    _queue.removeWhere((a) => done.contains(a.id));
    await _save();
    return synced;
  }

  Future<void> _save() => secureStorage.write(key: 'offline_queue', value: jsonEncode(_queue.map((a) => a.toJson()).toList()));
  Future<void> _load() async {
    final data = await secureStorage.read(key: 'offline_queue');
    if (data != null) {
      _queue.clear();
      _queue.addAll((jsonDecode(data) as List).map((e) => OfflineAction.fromJson(e)));
    }
  }

  int get pendingCount => _queue.length;
}
