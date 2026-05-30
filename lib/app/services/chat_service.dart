import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
    this.status,
    this.timestamp,
  });

  final String text;
  final bool isMe;
  final String time;
  final String? status;
  final DateTime? timestamp;

  factory ChatMessage.fromFirestore(DocumentSnapshot doc, String currentUserId) {
    final data = doc.data() as Map<String, dynamic>? ?? const <String, dynamic>{};
    final senderId = (data['senderId'] ?? '').toString();
    final isMe = senderId == currentUserId;
    final timestampValue = data['timestamp'];
    DateTime? dt;
    if (timestampValue is Timestamp) {
      dt = timestampValue.toDate();
    } else if (timestampValue is int) {
      dt = DateTime.fromMillisecondsSinceEpoch(timestampValue);
    } else if (timestampValue is String) {
      dt = DateTime.tryParse(timestampValue);
    }
    
    // Format simple time string
    String timeStr = 'Now';
    if (dt != null) {
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      final minute = dt.minute.toString().padLeft(2, '0');
      timeStr = '$hour:$minute $period';
    }

    return ChatMessage(
      text: (data['text'] ?? '').toString(),
      isMe: isMe,
      time: timeStr,
      status: data['status'] as String?,
      timestamp: dt,
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'isMe': isMe,
        'time': time,
        'status': status,
      };
}

class ChatService {
  ChatService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Gets or creates a chat session document between the client and trainer
  Future<String> getOrCreateChat(String trainerId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');
    if (trainerId.isEmpty) throw Exception('Trainer ID cannot be empty');

    // 1. Search for existing chat
    final existing = await _firestore
        .collection('chats')
        .where('userId', isEqualTo: userId)
        .where('trainerId', isEqualTo: trainerId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }

    // 2. Otherwise create a new chat document
    final newChat = await _firestore.collection('chats').add({
      'userId': userId,
      'trainerId': trainerId,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
    });

    return newChat.id;
  }

  /// Streams messages from a specific chat subcollection
  Stream<List<ChatMessage>> getMessagesStream(String chatId) {
    final currentUserId = _auth.currentUser?.uid ?? '';
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((doc) => ChatMessage.fromFirestore(doc, currentUserId))
          .toList();
    });
  }

  /// Sends a message inside a chat session
  Future<void> sendMessage(String chatId, String text) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final messageRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages');

    // Add message
    await messageRef.add({
      'senderId': userId,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'sent',
    });

    // Update last message in parent chat document
    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
  }
}
