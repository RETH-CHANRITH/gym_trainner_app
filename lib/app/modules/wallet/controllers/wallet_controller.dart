import 'dart:convert';
import 'package:flutter/foundation.dart';
// GetX removed for DI. Notifications controller is injected via constructor.
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../notifications/controllers/notifications_controller.dart';

class WalletController extends ChangeNotifier {
  static const _kBalance = 'wallet_balance';
  static const _kSpent = 'wallet_spent';
  static const _kSessions = 'wallet_sessions';
  static const _kTopUps = 'wallet_topups';
  static const _kTxList = 'wallet_transactions';

  // ─── Reactive state ───────────────────────────────────────────────────────
    double balance = 255.0;
    double spentThisMonth = 270.0;
    int totalSessions = 7;
    int topUps = 2;

    final List<Map<String, dynamic>> transactions =
      [
        {
          'title': 'Session — Alex Carter',
          'date': 'Mar 6, 2026',
          'amount': -65,
          'type': 'debit',
          'portrait': 10,
        },
        {
          'title': 'Session — Priya Shah',
          'date': 'Mar 3, 2026',
          'amount': -75,
          'type': 'debit',
          'portrait': 47,
        },
        {
          'title': 'Top-up via Card',
          'date': 'Mar 1, 2026',
          'amount': 200,
          'type': 'credit',
        },
        {
          'title': 'Session — Jordan Miles',
          'date': 'Feb 28, 2026',
          'amount': -55,
          'type': 'debit',
          'portrait': 11,
        },
        {
          'title': 'Session — Sam Rivera',
          'date': 'Feb 24, 2026',
          'amount': -70,
          'type': 'debit',
          'portrait': 12,
        },
        {
          'title': 'Top-up via Card',
          'date': 'Feb 20, 2026',
          'amount': 300,
          'type': 'credit',
        },
        {
          'title': 'Session — Chris Lee',
          'date': 'Feb 18, 2026',
          'amount': -80,
          'type': 'debit',
          'portrait': 13,
        },
      ];

  /// Groups all session debits by trainer name → total paid + session count.
  List<Map<String, dynamic>> get trainerSummary {
    final Map<String, Map<String, dynamic>> map = {};
    for (final t in transactions) {
      if (t['type'] != 'debit' || !(t['title'] as String).startsWith('Session'))
        continue;
      final name = (t['title'] as String).replaceFirst('Session — ', '');
      final amount = (t['amount'] as int).abs();
      if (map.containsKey(name)) {
        map[name]!['total'] = (map[name]!['total'] as int) + amount;
        map[name]!['count'] = (map[name]!['count'] as int) + 1;
      } else {
        map[name] = {
          'name': name,
          'total': amount,
          'count': 1,
          'portrait': t['portrait'],
        };
      }
    }
    final list = map.values.toList();
    list.sort((a, b) => (b['total'] as int).compareTo(a['total'] as int));
    return list;
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  final NotificationsController? _notifications;

  WalletController([this._notifications]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    balance = prefs.getDouble(_kBalance) ?? balance;
    spentThisMonth = prefs.getDouble(_kSpent) ?? spentThisMonth;
    totalSessions = prefs.getInt(_kSessions) ?? totalSessions;
    topUps = prefs.getInt(_kTopUps) ?? topUps;
    final raw = prefs.getString(_kTxList);
    if (raw != null) {
      final List<dynamic> decoded = jsonDecode(raw);
      transactions
        ..clear()
        ..addAll(decoded.map((e) => Map<String, dynamic>.from(e as Map)));
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble(_kBalance, balance);
    prefs.setDouble(_kSpent, spentThisMonth);
    prefs.setInt(_kSessions, totalSessions);
    prefs.setInt(_kTopUps, topUps);
    prefs.setString(_kTxList, jsonEncode(transactions));
  }

  void addFunds(double amount) {
    balance += amount;
    topUps += 1;
    transactions.insert(0, {
      'title': 'Top-up via Card',
      'date': _today(),
      'amount': amount.toInt(),
      'type': 'credit',
    });
    notifyListeners();
    _save();
    _pushNotification(
      title: 'Deposit Successful',
      body:
          '\$${amount.toStringAsFixed(0)} has been added to your wallet. New balance: \$${balance.toStringAsFixed(2)}.',
      icon: 'payment',
      color: 'neon',
    );
    showAppSnackBar('Funds Added', '\$${amount.toStringAsFixed(0)} added to your wallet.');
  }

  /// Deducts [amount] from the wallet to pay for a trainer session.
  /// Returns true if successful, false if insufficient balance.
  bool payForSession(String trainerName, int amount, {int? portrait}) {
    if (amount > balance) {
      showAppSnackBar('Insufficient Balance', 'Top up your wallet to pay for this session.');
      return false;
    }
    balance -= amount;
    spentThisMonth += amount;
    totalSessions += 1;
    transactions.insert(0, {
      'title': 'Session — $trainerName',
      'date': _today(),
      'amount': -amount,
      'type': 'debit',
      if (portrait != null) 'portrait': portrait,
    });
    notifyListeners();
    _save();
    return true;
  }

  void withdraw(double amount) {
    if (amount > balance) {
      showAppSnackBar('Insufficient Balance', 'You don\'t have enough funds.');
      return;
    }
    balance -= amount;
    transactions.insert(0, {
      'title': 'Withdrawal',
      'date': _today(),
      'amount': -amount.toInt(),
      'type': 'debit',
    });
    notifyListeners();
    _save();
    _pushNotification(
      title: 'Withdrawal Submitted',
      body:
          '\$${amount.toStringAsFixed(0)} withdrawal is being processed. Funds arrive in 1-3 business days.',
      icon: 'payment',
      color: 'sky',
    );
    showAppSnackBar('Withdrawal Submitted', '\$${amount.toStringAsFixed(0)} will arrive in 1-3 business days.');
  }

  void _pushNotification({
    required String title,
    required String body,
    required String icon,
    required String color,
  }) {
    if (_notifications != null) {
      _notifications.addNotification({
        'title': title,
        'body': body,
        'time': 'Just now',
        'icon': icon,
        'read': false,
        'color': color,
        'route': '/wallet',
        'routeArgs': null,
      });
    }
  }

  String _today() {
    final now = DateTime.now();
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[now.month]} ${now.day}, ${now.year}';
  }
}
