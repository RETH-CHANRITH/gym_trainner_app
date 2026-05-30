import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final messagingControllerProvider = NotifierProvider<MessagingController, List<Map<String, dynamic>>>(MessagingController.new);

class MessagingController extends Notifier<List<Map<String, dynamic>>> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription? _chatsSub;

  @override
  List<Map<String, dynamic>> build() {
    _listenToChats();
    ref.onDispose(() => _chatsSub?.cancel());
    return <Map<String, dynamic>>[];
  }

  void _listenToChats() {
    final currentId = _auth.currentUser?.uid;
    if (currentId == null) return;

    _chatsSub = _firestore
        .collection('chats')
        .snapshots()
        .listen((snap) async {
      final List<Map<String, dynamic>> list = [];
      final docs = snap.docs.where((d) {
        final data = d.data();
        return data['userId'] == currentId || data['trainerId'] == currentId;
      }).toList();

      for (final doc in docs) {
        final data = doc.data();
        final userId = data['userId'] as String? ?? '';
        final trainerId = data['trainerId'] as String? ?? '';
        final otherId = (userId == currentId) ? trainerId : userId;
        if (otherId.isEmpty) continue;

        var otherName = 'User';
        var specialty = 'Client';
        var portrait = 10;
        var isOnline = false;

        try {
          final uSnap = await _firestore.collection('users').doc(otherId).get();
          if (uSnap.exists) {
            final uData = uSnap.data();
            otherName = uData?['name'] ?? uData?['fullName'] ?? 'User';
            specialty = uData?['role'] == 'trainer' || uData?['userType'] == 'trainer'
                ? (uData?['specialty'] ?? uData?['speciality'] ?? 'Trainer')
                : 'Client';
            final rawPortrait = uData?['portrait'] ?? uData?['portraitIndex'];
            portrait = rawPortrait is int ? rawPortrait : (otherId.hashCode.abs() % 50);
            isOnline = uData?['isActive'] ?? uData?['active'] ?? false;
          }
        } catch (_) {}

        final lastMsgTime = data['lastMessageTime'];
        var timeStr = 'Now';
        if (lastMsgTime is Timestamp) {
          final dt = lastMsgTime.toDate();
          final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
          final period = dt.hour >= 12 ? 'PM' : 'AM';
          timeStr = '$hour:${dt.minute.toString().padLeft(2, '0')} $period';
        }

        list.add({
          'chatId': doc.id,
          'trainerId': trainerId,
          'name': otherName,
          'specialty': specialty,
          'message': data['lastMessage'] ?? 'Start chatting...',
          'time': timeStr,
          'unread': 0,
          'online': isOnline,
          'portrait': portrait,
        });
      }
      state = list;
    });
  }

  Future<void> fetchMessages() async {}

  Future<void> sendMessage(Map<String, dynamic> message) async {}
}
