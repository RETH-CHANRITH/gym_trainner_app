import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../notifications/controllers/notifications_controller.dart';
import '../../../services/snackbar_service.dart';

class WalletState {
  const WalletState({
    required this.balance,
    required this.spentThisMonth,
    required this.totalSessions,
    required this.topUps,
    required this.transactions,
  });

  final double balance;
  final double spentThisMonth;
  final int totalSessions;
  final int topUps;
  final List<Map<String, dynamic>> transactions;

  WalletState copyWith({
    double? balance,
    double? spentThisMonth,
    int? totalSessions,
    int? topUps,
    List<Map<String, dynamic>>? transactions,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      spentThisMonth: spentThisMonth ?? this.spentThisMonth,
      totalSessions: totalSessions ?? this.totalSessions,
      topUps: topUps ?? this.topUps,
      transactions: transactions ?? this.transactions,
    );
  }
}

final walletControllerProvider =
    NotifierProvider<WalletController, WalletState>(WalletController.new);

class WalletController extends Notifier<WalletState> {
  static const _kBalance = 'wallet_balance';
  static const _kSpent = 'wallet_spent';
  static const _kSessions = 'wallet_sessions';
  static const _kTopUps = 'wallet_topups';
  static const _kTxList = 'wallet_transactions';

  @override
  WalletState build() {
    unawaited(_load());
    return WalletState(
      balance: 255.0,
      spentThisMonth: 270.0,
      totalSessions: 7,
      topUps: 2,
      transactions: [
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
      ],
    );
  }

  /// Groups all session debits by trainer name → total paid + session count.
  List<Map<String, dynamic>> get trainerSummary {
    final Map<String, Map<String, dynamic>> map = {};
    for (final t in state.transactions) {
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

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final balance = prefs.getDouble(_kBalance) ?? state.balance;
    final spent = prefs.getDouble(_kSpent) ?? state.spentThisMonth;
    final sessions = prefs.getInt(_kSessions) ?? state.totalSessions;
    final topUps = prefs.getInt(_kTopUps) ?? state.topUps;
    final raw = prefs.getString(_kTxList);
    var transactions = state.transactions;
    if (raw != null) {
      final List<dynamic> decoded = jsonDecode(raw);
      transactions =
          decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    state = state.copyWith(
      balance: balance,
      spentThisMonth: spent,
      totalSessions: sessions,
      topUps: topUps,
      transactions: transactions,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble(_kBalance, state.balance);
    prefs.setDouble(_kSpent, state.spentThisMonth);
    prefs.setInt(_kSessions, state.totalSessions);
    prefs.setInt(_kTopUps, state.topUps);
    prefs.setString(_kTxList, jsonEncode(state.transactions.toList()));
  }

  void addFunds(double amount) {
    final nextTransactions = [
      {
        'title': 'Top-up via Card',
        'date': _today(),
        'amount': amount.toInt(),
        'type': 'credit',
      },
      ...state.transactions,
    ];
    state = state.copyWith(
      balance: state.balance + amount,
      topUps: state.topUps + 1,
      transactions: nextTransactions,
    );
    _save();
    _pushNotification(
      title: 'Deposit Successful',
      body:
          '\$${amount.toStringAsFixed(0)} has been added to your wallet. New balance: \$${balance.value.toStringAsFixed(2)}.',
      icon: 'payment',
      color: 'neon',
    );
    SnackbarService.show(
      'Funds Added',
      '\$${amount.toStringAsFixed(0)} added to your wallet.',
    );
  }

  /// Deducts [amount] from the wallet to pay for a trainer session.
  /// Returns true if successful, false if insufficient balance.
  bool payForSession(String trainerName, int amount, {int? portrait}) {
    if (amount > state.balance) {
      SnackbarService.show(
        'Insufficient Balance',
        'Top up your wallet to pay for this session.',
      );
      return false;
    }
    final nextTransactions = [
      {
        'title': 'Session — $trainerName',
        'date': _today(),
        'amount': -amount,
        'type': 'debit',
        if (portrait != null) 'portrait': portrait,
      },
      ...state.transactions,
    ];
    state = state.copyWith(
      balance: state.balance - amount,
      spentThisMonth: state.spentThisMonth + amount,
      totalSessions: state.totalSessions + 1,
      transactions: nextTransactions,
    );
    _save();
    return true;
  }

  void withdraw(double amount) {
    if (amount > state.balance) {
      SnackbarService.show(
        'Insufficient Balance',
        'You don\'t have enough funds.',
      );
      return;
    }
    final nextTransactions = [
      {
        'title': 'Withdrawal',
        'date': _today(),
        'amount': -amount.toInt(),
        'type': 'debit',
      },
      ...state.transactions,
    ];
    state = state.copyWith(
      balance: state.balance - amount,
      transactions: nextTransactions,
    );
    _save();
    _pushNotification(
      title: 'Withdrawal Submitted',
      body:
          '\$${amount.toStringAsFixed(0)} withdrawal is being processed. Funds arrive in 1-3 business days.',
      icon: 'payment',
      color: 'sky',
    );
    SnackbarService.show(
      'Withdrawal Submitted',
      '\$${amount.toStringAsFixed(0)} will arrive in 1-3 business days.',
    );
  }

  void _pushNotification({
    required String title,
    required String body,
    required String icon,
    required String color,
  }) {
    ref.read(notificationsControllerProvider.notifier).addNotification({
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
