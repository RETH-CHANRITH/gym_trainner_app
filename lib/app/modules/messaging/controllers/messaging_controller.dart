import 'package:flutter_riverpod/flutter_riverpod.dart';

final messagingControllerProvider = NotifierProvider<MessagingController, List<Map<String, dynamic>>>(MessagingController.new);

class MessagingController extends Notifier<List<Map<String, dynamic>>> {
  @override
  List<Map<String, dynamic>> build() => <Map<String, dynamic>>[];

  Future<void> fetchMessages() async {
    // TODO: implement Firestore fetch and set state
  }

  Future<void> sendMessage(Map<String, dynamic> message) async {
    // TODO: implement send logic
    state = [...state, message];
  }
}
