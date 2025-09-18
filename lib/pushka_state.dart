import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pushka_demo/api_service.dart';

class PushkaModel {
  final String id;
  final String orgName;
  final double currentAmount;
  final double goalAmount;

  PushkaModel({
    required this.id,
    required this.orgName,
    this.currentAmount = 0.0,
    this.goalAmount = 100.0,
  });

  factory PushkaModel.fromJson(Map<String, dynamic> json) {
    return PushkaModel(
      id: json['id'],
      orgName: json['orgName'],
      currentAmount: (json['currentAmount'] as num).toDouble(),
      goalAmount: (json['goalAmount'] as num).toDouble(),
    );
  }
}

class PushkaList extends AsyncNotifier<List<PushkaModel>> {
  @override
  Future<List<PushkaModel>> build() async {
    return ref.read(apiServiceProvider).getPushkas();
  }

  Future<void> addDonation(String pushkaId, double amount) async {
    final apiService = ref.read(apiServiceProvider);
    try {
      await apiService.addDonation(pushkaId: pushkaId, amount: amount);
      ref.invalidateSelf();
      await future;
    } catch (e) {
      print('Failed to add donation: $e');
    }
  }

  Future<void> createPushka({
    required String orgName,
    required double goalAmount,
  }) async {
    final apiService = ref.read(apiServiceProvider);
    try {
      await apiService.createPushka(orgName: orgName, goalAmount: goalAmount);
      ref.invalidateSelf();
      await future;
    } catch (e) {
      print('Failed to create pushka: $e');
    }
  }
}

final pushkaListProvider = AsyncNotifierProvider<PushkaList, List<PushkaModel>>(
  PushkaList.new,
);
