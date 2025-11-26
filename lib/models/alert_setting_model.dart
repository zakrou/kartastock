import 'package:flutter/material.dart';

class AlertSettingModel {
  final String id;
  final String userId;
  final bool emailAlertsEnabled;
  final TimeOfDay dailyReportTime;
  final bool lowStockAlerts;
  final bool pendingRequestsAlerts;
  final DateTime createdAt;
  final DateTime updatedAt;

  AlertSettingModel({
    required this.id,
    required this.userId,
    required this.emailAlertsEnabled,
    required this.dailyReportTime,
    required this.lowStockAlerts,
    required this.pendingRequestsAlerts,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AlertSettingModel.fromJson(Map<String, dynamic> json) {
    // Parse time format "HH:mm:ss"
    final timeParts = (json['daily_report_time'] as String).split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    return AlertSettingModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      emailAlertsEnabled: json['email_alerts_enabled'] as bool,
      dailyReportTime: TimeOfDay(hour: hour, minute: minute),
      lowStockAlerts: json['low_stock_alerts'] as bool,
      pendingRequestsAlerts: json['pending_requests_alerts'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    final timeString = '${dailyReportTime.hour.toString().padLeft(2, '0')}:'
        '${dailyReportTime.minute.toString().padLeft(2, '0')}:00';

    return {
      'id': id,
      'user_id': userId,
      'email_alerts_enabled': emailAlertsEnabled,
      'daily_report_time': timeString,
      'low_stock_alerts': lowStockAlerts,
      'pending_requests_alerts': pendingRequestsAlerts,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  AlertSettingModel copyWith({
    String? id,
    String? userId,
    bool? emailAlertsEnabled,
    TimeOfDay? dailyReportTime,
    bool? lowStockAlerts,
    bool? pendingRequestsAlerts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AlertSettingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      emailAlertsEnabled: emailAlertsEnabled ?? this.emailAlertsEnabled,
      dailyReportTime: dailyReportTime ?? this.dailyReportTime,
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      pendingRequestsAlerts: pendingRequestsAlerts ?? this.pendingRequestsAlerts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Valeurs par défaut
  factory AlertSettingModel.defaultSettings(String userId) {
    return AlertSettingModel(
      id: '',
      userId: userId,
      emailAlertsEnabled: true,
      dailyReportTime: const TimeOfDay(hour: 8, minute: 0), // 8h00
      lowStockAlerts: true,
      pendingRequestsAlerts: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
