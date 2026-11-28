import 'package:flutter/material.dart';

class NotificationGroup {
  final String title;
  final List<NotificationItem> notifications;

  NotificationGroup({required this.title, required this.notifications});
}

class NotificationItem {
  final Widget icon;
  final String title;
  final String time;
  final String? subtitle;
  final List<NotificationAction>? actions;

  NotificationItem({
    required this.icon,
    required this.title,
    required this.time,
    this.subtitle,
    this.actions,
  });
}

class NotificationAction {
  final String label;
  final Color color;

  NotificationAction({required this.label, required this.color});
}
