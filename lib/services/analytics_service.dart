// lib/services/analytics_service.dart
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  AnalyticsService._();
  static final instance = AnalyticsService._();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }
}


// lib/services/analytics_service.dart
// import 'package:firebase_analytics/firebase_analytics.dart';

// class AnalyticsService {
//   // 1. Tạo biến static instance
//   static final AnalyticsService _instance = AnalyticsService._internal();

//   // 2. Factory constructor để trả về instance duy nhất
//   factory AnalyticsService() {
//     return _instance;
//   }

//   // 3. Private constructor
//   AnalyticsService._internal(); 

//   final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

//   Future<void> logSearch(String searchTerm) async {
//     // Tên tham số là 'search_term', đúng rồi.
//     await _analytics.logSearch(search_term: searchTerm);
//   }
// }