// import 'package:flutter/material.dart';
//
// enum NotificationCategory { attendance, leads, clients, employee }
//
// class AppNotification {
//   final String id;
//   final String title;
//   final String message;
//   final NotificationCategory category;
//   final DateTime timestamp;
//   final String? location;
//   bool isRead;
//
//   AppNotification({
//     required this.id,
//     required this.title,
//     required this.message,
//     required this.category,
//     required this.timestamp,
//     this.location,
//     this.isRead = false,
//   });
// }
//
// class NotificationService extends ChangeNotifier {
//   static final NotificationService _instance = NotificationService._internal();
//   factory NotificationService() => _instance;
//   NotificationService._internal();
//
//   final List<AppNotification> _notifications = [
//     AppNotification(
//       id: '1',
//       title: 'Shift Punch Out Recorded',
//       message: 'Shift closed successfully. Biometric verification complete.',
//       category: NotificationCategory.attendance,
//       timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
//       location: 'Plot 42, Electronics Complex, Salt Lake Sector V',
//       isRead: false,
//     ),
//     AppNotification(
//       id: '2',
//       title: 'New High-Value Lead Assigned',
//       message: 'Apex Technologies requested an enterprise demo for 50 licenses.',
//       category: NotificationCategory.leads,
//       timestamp: DateTime.now().subtract(const Duration(hours: 2)),
//       isRead: false,
//     ),
//     AppNotification(
//       id: '3',
//       title: 'Client Meeting Confirmed',
//       message: 'Quarterly review with Rohan Sharma scheduled for tomorrow at 2:00 PM.',
//       category: NotificationCategory.clients,
//       timestamp: DateTime.now().subtract(const Duration(hours: 5)),
//       isRead: true,
//     ),
//     AppNotification(
//       id: '4',
//       title: 'Morning Punch In Recorded',
//       message: 'Shift began. Geotag & 3-blink liveness authenticated.',
//       category: NotificationCategory.attendance,
//       timestamp: DateTime.now().subtract(const Duration(hours: 8)),
//       location: 'Tower 3, IT Park, Salt Lake Sector V',
//       isRead: true,
//     ),
//     AppNotification(
//       id: '5',
//       title: 'Employee Target Achieved',
//       message: 'You have achieved 85% of your weekly client conversion target.',
//       category: NotificationCategory.employee,
//       timestamp: DateTime.now().subtract(const Duration(days: 1)),
//       isRead: true,
//     ),
//   ];
//
//   List<AppNotification> get notifications => List.unmodifiable(_notifications);
//
//   int get unreadCount => _notifications.where((n) => !n.isRead).length;
//
//   void addNotification({
//     required String title,
//     required String message,
//     required NotificationCategory category,
//     String? location,
//   }) {
//     _notifications.insert(
//       0,
//       AppNotification(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         title: title,
//         message: message,
//         category: category,
//         timestamp: DateTime.now(),
//         location: location,
//         isRead: false,
//       ),
//     );
//     notifyListeners();
//   }
//
//   void deleteNotification(String id) {
//     _notifications.removeWhere((n) => n.id == id);
//     notifyListeners();
//   }
//
//   void restoreNotification(AppNotification notification, {int? index}) {
//     if (index != null && index >= 0 && index <= _notifications.length) {
//       _notifications.insert(index, notification);
//     } else {
//       _notifications.insert(0, notification);
//     }
//     notifyListeners();
//   }
//
//   void markAsRead(String id) {
//     final index = _notifications.indexWhere((n) => n.id == id);
//     if (index != -1 && !_notifications[index].isRead) {
//       _notifications[index].isRead = true;
//       notifyListeners();
//     }
//   }
//
//   void markAllAsRead() {
//     for (var n in _notifications) {
//       n.isRead = true;
//     }
//     notifyListeners();
//   }
//
//   void clearAll() {
//     _notifications.clear();
//     notifyListeners();
//   }
// }

import 'package:flutter/material.dart';

import '../services/api_service.dart';

enum NotificationCategory {
  attendance,
  leads,
  clients,
  employee,
  announcement,
  warning,
  success,
  info,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final DateTime timestamp;
  final String? location;
  final String? link;
  final String? priority;
  final bool isServerBacked;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.timestamp,
    this.location,
    this.link,
    this.priority,
    this.isServerBacked = true,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? json['category'] ?? '')
        .toString()
        .toLowerCase();
    final cat = switch (typeStr) {
      'success' => NotificationCategory.success,
      'warning' => NotificationCategory.warning,
      'attendance' => NotificationCategory.attendance,
      'lead' || 'leads' => NotificationCategory.leads,
      'client' || 'clients' => NotificationCategory.clients,
      'announcement' => NotificationCategory.announcement,
      'info' => NotificationCategory.info,
      _ => NotificationCategory.employee,
    };
    final timestamp =
        DateTime.tryParse(
          (json['createdAt'] ?? json['timestamp'] ?? json['date'] ?? '')
              .toString(),
        ) ??
        DateTime.now();
    final readValue = json['read'] ?? json['isRead'] ?? json['status'];

    return AppNotification(
      id: (json['id'] ?? json['_id'] ?? json['notificationId'] ?? '')
          .toString(),
      title: (json['title'] ?? json['subject'] ?? 'Notification').toString(),
      message: (json['message'] ?? json['description'] ?? '').toString(),
      category: cat,
      timestamp: timestamp,
      location: json['location']?.toString(),
      link: (json['link'] ?? json['url'])?.toString(),
      priority: json['priority']?.toString(),
      isRead:
          readValue == true ||
          readValue?.toString().toLowerCase() == 'true' ||
          readValue?.toString().toLowerCase() == 'read',
    );
  }
}

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  int? _serverUnreadCount;
  bool? _lastUnreadOnly;

  List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount =>
      _serverUnreadCount ?? _notifications.where((n) => !n.isRead).length;

  List<dynamic> _responseList(dynamic response) {
    if (response is List) return response;
    if (response is! Map) return const [];
    final data = response['data'] ?? response['notifications'];
    if (data is List) return data;
    if (data is Map) {
      for (final key in const ['notifications', 'items', 'records']) {
        if (data[key] is List) return data[key] as List<dynamic>;
      }
    }
    return const [];
  }

  Future<void> fetchNotifications({bool unreadOnly = false}) async {
    if (_isLoading) return;
    if (_lastUnreadOnly != null && _lastUnreadOnly != unreadOnly) {
      _notifications = [];
    }
    _lastUnreadOnly = unreadOnly;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.getNotifications(
        unreadOnly: unreadOnly,
      );
      if (response == null || response['success'] != true) {
        throw StateError(
          response?['message']?.toString() ?? 'Could not load notifications.',
        );
      }
      final listData = _responseList(response);
      _notifications = listData
          .whereType<Map>()
          .map(
            (item) => AppNotification.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
      final data = response['data'];
      final unreadValue =
          response['unreadCount'] ?? (data is Map ? data['unreadCount'] : null);
      _serverUnreadCount = unreadValue is num
          ? unreadValue.toInt()
          : int.tryParse(unreadValue?.toString() ?? '');
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addNotification({
    required String title,
    required String message,
    required NotificationCategory category,
    String? location,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: message,
        category: category,
        timestamp: DateTime.now(),
        location: location,
        isServerBacked: false,
        isRead: false,
      ),
    );
    if (_serverUnreadCount != null) {
      _serverUnreadCount = _serverUnreadCount! + 1;
    }
    notifyListeners();
  }

  Future<void> deleteNotification(String id) async {
    final index = _notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index < 0) return;
    final notification = _notifications[index];
    if (!notification.isServerBacked || id.isEmpty) {
      throw StateError('This notification cannot be deleted from the server.');
    }
    final response = await ApiService.deleteNotification(id);
    if (response?['success'] != true) {
      throw StateError(
        response?['message']?.toString() ?? 'Could not delete notification.',
      );
    }
    if (!notification.isRead &&
        _serverUnreadCount != null &&
        _serverUnreadCount! > 0) {
      _serverUnreadCount = _serverUnreadCount! - 1;
    }
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void restoreNotification(AppNotification notification, {int? index}) {
    if (index != null && index >= 0 && index <= _notifications.length) {
      _notifications.insert(index, notification);
    } else {
      _notifications.insert(0, notification);
    }
    if (!notification.isRead && _serverUnreadCount != null) {
      _serverUnreadCount = _serverUnreadCount! + 1;
    }
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    if (id.isEmpty) {
      throw StateError('This notification does not have a server ID.');
    }
    final response = await ApiService.markNotificationAsRead(
      notificationId: id,
      all: false,
    );
    if (response?['success'] != true) {
      throw StateError(
        response?['message']?.toString() ??
            'Could not mark notification as read.',
      );
    }
    _notifications[index].isRead = true;
    if (_serverUnreadCount != null && _serverUnreadCount! > 0) {
      _serverUnreadCount = _serverUnreadCount! - 1;
    }
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    final response = await ApiService.markNotificationAsRead(all: true);
    if (response?['success'] != true) {
      throw StateError(
        response?['message']?.toString() ??
            'Could not mark all notifications as read.',
      );
    }
    for (final notification in _notifications) {
      notification.isRead = true;
    }
    _serverUnreadCount = 0;
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    _serverUnreadCount = 0;
    notifyListeners();
  }
}
