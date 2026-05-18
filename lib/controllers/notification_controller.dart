import 'package:flutter/foundation.dart';
import '../data/repositories/notification_repository.dart';
import '../data/models/notification_model.dart';

class NotificationController extends ChangeNotifier {
  final NotificationRepository _notificationRepository;
  final String userId;

  NotificationController({
    required NotificationRepository notificationRepository,
    required this.userId,
  }) : _notificationRepository = notificationRepository {
    loadNotifications();
    _listenToUnreadCount();
  }

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasUnread => _unreadCount > 0;

  void _listenToUnreadCount() {
    _notificationRepository.getUnreadNotificationCountStream(userId).listen((count) {
      _unreadCount = count;
      notifyListeners();
    });
  }

  Future<void> loadNotifications() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _notifications = await _notificationRepository.getUserNotifications(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<NotificationModel>> getNotificationsStream() {
    return _notificationRepository.getUserNotificationsStream(userId);
  }

  Future<bool> markAsRead(String notificationId) async {
    try {
      await _notificationRepository.markNotificationAsRead(userId, notificationId);
      await loadNotifications();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAllAsRead() async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _notificationRepository.markAllNotificationsAsRead(userId);
      await loadNotifications();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _notificationRepository.deleteNotification(userId, notificationId);
      await loadNotifications();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllNotifications() async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _notificationRepository.deleteAllNotifications(userId);
      _notifications = [];
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
