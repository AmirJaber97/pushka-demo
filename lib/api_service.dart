import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pushka_demo/pushka_state.dart';

class ApiService {
  // static final String _baseUrl = Platform.isAndroid
  //     ? 'http://10.0.2.2:3000'
  //     : 'http://localhost:3000';
  static const String _baseUrl = 'https://pushka-be-demo.onrender.com';

  final Dio _dio = Dio(BaseOptions(baseUrl: _baseUrl));

  Future<List<PushkaModel>> getPushkas() async {
    try {
      final response = await _dio.get('/pushkas');
      final List<dynamic> data = response.data;
      return data.map((json) => PushkaModel.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching pushkas: $e');
      rethrow;
    }
  }

  Future<void> addDonation({
    required String pushkaId,
    required double amount,
  }) async {
    try {
      await _dio.post('/pushkas/$pushkaId/donate', data: {'amount': amount});
    } catch (e) {
      print('Error adding donation: $e');
      rethrow;
    }
  }

  Future<void> createPushka({
    required String orgName,
    required double goalAmount,
  }) async {
    try {
      await _dio.post(
        '/pushkas',
        data: {'orgName': orgName, 'goalAmount': goalAmount},
      );
    } catch (e) {
      print('Error creating pushka: $e');
      rethrow;
    }
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());
