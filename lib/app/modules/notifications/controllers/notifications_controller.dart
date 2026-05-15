import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';

class NotificationsState {
  const NotificationsState({
    required this.notifications,
    required this.unreadCount,
  });

  final List<Map<String, dynamic>> notifications;
  final int unreadCount;

  NotificationsState copyWith({
    List<Map<String, dynamic>>? notifications,
    int? unreadCount,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

final notificationsControllerProvider =
    NotifierProvider<NotificationsController, NotificationsState>(
      NotificationsController.new,
    );

class NotificationsController extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    final initial = [
      {
        'title': 'Booking Reminder',
        'body': 'Tomorrow: John Smith at 10:00 AM — Strength & HIIT session.',
        'time': '1 day ago',
        'icon': 'calendar',
        'read': false,
        'color': 'lilac',
        'route': '/my-bookings',
        'routeArgs': null,
      },
      {
        'title': 'Session Alert',
        'body': 'Your session with Alex Carter starts in 30 minutes!',
        'time': '30 min ago',
        'icon': 'alarm',
        'read': false,
        'color': 'coral',
        'route': '/my-bookings',
        'routeArgs': null,
      },
      {
        'title': 'Payment Confirmed',
        'body': '\$30.00 payment confirmed for your session with Priya Shah.',
        'time': '2 hrs ago',
        'icon': 'payment',
        'read': false,
        'color': 'neon',
        'route': '/wallet',
        'routeArgs': null,
      },
      {
        'title': 'New Message',
        'body': 'John Smith sent you a message.',
        'time': '3 hrs ago',
        'icon': 'chat',
        'read': true,
        'color': 'sky',
        'route': '/message-screen',
        'routeArgs': {
          'name': 'John Smith',
          'specialty': 'Strength Training',
          'portrait': 11,
          'online': true,
        },
      },
      {
        'title': 'Review Request',
        'body':
            'How was your session? Rate your experience with Jordan Miles.',
        'time': '5 hrs ago',
        'icon': 'review',
        'read': true,
        'color': 'gold',
        'route': '/my-bookings',
        'routeArgs': null,
      },
      {
        'title': 'Promotion',
        'body': 'Limited time! Get 20% OFF your next session. Claim now.',
        'time': '1 day ago',
        'icon': 'promo',
        'read': true,
        'color': 'neon',
        'route': '/search',
        'routeArgs': null,
      },
    ];

    return NotificationsState(
      notifications: initial,
      unreadCount: _countUnread(initial),
    );
  }

  int _countUnread(List<Map<String, dynamic>> list) {
    return list.where((n) => n['read'] == false).length;
  }

  void markAllRead() {
    final updated = state.notifications
        .map((n) => {...n, 'read': true})
        .toList(growable: false);
    state = state.copyWith(
      notifications: updated,
      unreadCount: 0,
    );
  }

  void tappedNotification(Map<String, dynamic> n) {
    final updated = state.notifications.map((item) {
      if (identical(item, n)) {
        return {...item, 'read': true};
      }
      return item;
    }).toList(growable: false);
    state = state.copyWith(
      notifications: updated,
      unreadCount: _countUnread(updated),
    );
    final route = n['route'] as String?;
    if (route != null && route.isNotEmpty) {
      AppRouter.push(route, extra: n['routeArgs']);
    }
  }

  void addNotification(Map<String, dynamic> notif) {
    final updated = [notif, ...state.notifications];
    state = state.copyWith(
      notifications: updated,
      unreadCount: _countUnread(updated),
    );
  }
}
