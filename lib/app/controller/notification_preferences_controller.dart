import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';

/// Per-category push / e-mail notification switches.
class NotificationPreferencesController extends GetxController {
  static const List<String> categories = [
    'bookings',
    'reminders',
    'reviews',
    'chat',
  ];
  static const List<String> channels = ['push', 'email'];

  final status = Status.loading.obs;

  /// category -> channel -> enabled (defaults mirror the backend defaults)
  final RxMap<String, Map<String, bool>> prefs = <String, Map<String, bool>>{
    'bookings': {'push': true, 'email': true},
    'reminders': {'push': true, 'email': false},
    'reviews': {'push': true, 'email': false},
    'chat': {'push': true, 'email': false},
  }.obs;

  bool value(String category, String channel) =>
      prefs[category]?[channel] ?? false;

  void _apply(dynamic data) {
    if (data is! Map) return;
    for (final c in categories) {
      final entry = data[c];
      if (entry is Map) {
        prefs[c] = {
          for (final ch in channels)
            ch: entry[ch] is bool ? entry[ch] as bool : value(c, ch),
        };
      }
    }
    prefs.refresh();
  }

  Future<void> load() async {
    status.value = Status.loading;
    final response = await ApiClient.getData(ApiUrl.notificationPreferences);
    if (response.statusCode == 200 && response.body is Map) {
      _apply(response.body['data']);
      status.value = Status.completed;
    } else {
      status.value = response.statusText == ApiClient.noInternetMessage
          ? Status.internetError
          : Status.error;
      ApiChecker.checkApi(response);
    }
  }

  /// Optimistic update; reverts when the request fails.
  Future<void> toggle(String category, String channel, bool enabled) async {
    final previous = value(category, channel);
    prefs[category] = {...?prefs[category], channel: enabled};
    prefs.refresh();

    final body = {
      category: {channel: enabled},
    };
    final response = await ApiClient.patchData(
        ApiUrl.notificationPreferences, jsonEncode(body));
    if (response.statusCode == 200 && response.body is Map) {
      _apply(response.body['data']);
    } else {
      prefs[category] = {...?prefs[category], channel: previous};
      prefs.refresh();
      ApiChecker.checkApi(response);
    }
  }

  @override
  void onInit() {
    load();
    super.onInit();
  }
}
