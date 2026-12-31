import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';

class NotificationService extends ChangeNotifier {
  NotificationService() {
    final now = DateTime.now();
    _items.addAll([
      AppNotification(
        id: 'notif-1',
        title: 'New request from Maya Patel',
        message: 'Requested to connect for Town Hall Speaking Circle.',
        createdAt: now.subtract(const Duration(minutes: 45)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif-2',
        title: 'New request from David Kim',
        message: 'Requested to join Public Form & Letter Workshop.',
        createdAt: now.subtract(const Duration(hours: 6)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif-3',
        title: 'Civic update resolved',
        message: 'Water leak repaired near Riverside Trail Marker 3.',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ]);
  }

  final List<AppNotification> _items = [];

  List<AppNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((item) => !item.isRead).length;

  void notifyNewRequest({
    required String title,
    required String message,
  }) {
    _items.insert(
      0,
      AppNotification(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        createdAt: DateTime.now(),
        isRead: false,
      ),
    );
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllAsRead() {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}

class NotificationScope extends InheritedNotifier<NotificationService> {
  const NotificationScope({
    super.key,
    required NotificationService notificationService,
    required super.child,
  }) : super(notifier: notificationService);

  static NotificationService of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<NotificationScope>();
    assert(scope != null, 'No NotificationScope found in widget tree.');
    return scope!.notifier!;
  }
}
