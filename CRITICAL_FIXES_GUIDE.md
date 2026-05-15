# CRITICAL FIXES IMPLEMENTATION GUIDE

## Status: 3 Critical Issues Fixed/In Progress

---

## ✅ FIX #1: COMPLETED - Added Firebase Cloud Messaging (FCM)

### What Was Done
1. ✅ Added `firebase_messaging: ^14.7.0` to `pubspec.yaml`
2. ✅ Added `flutter_stripe: ^11.0.0` to `pubspec.yaml`
3. ✅ Removed unused `supabase_flutter` dependency
4. ✅ Added FCM initialization to `lib/main.dart`
5. ✅ Added background message handler
6. ✅ Added permissions to `AndroidManifest.xml`:
   - `POST_NOTIFICATIONS` (Android 13+)
   - `CAMERA` and media read permissions
   - `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` (Android 13+)

### Files Modified
- `pubspec.yaml` - Added FCM and Stripe packages
- `lib/main.dart` - FCM initialization code
- `android/app/src/main/AndroidManifest.xml` - Added required permissions

### Next Steps (4-5 hours of work)

**1. Update Notification Service** (1 hour)
```dart
// Create: lib/app/services/notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final _messaging = FirebaseMessaging.instance;
  
  static Future<void> init() async {
    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Listen to terminated app messages
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }
  
  static void _handleForegroundMessage(RemoteMessage message) {
    print('📬 Foreground message: ${message.notification?.title}');
    // TODO: Show local notification
  }
  
  static void _handleMessageOpenedApp(RemoteMessage message) {
    print('📨 App opened from notification: ${message.data}');
    // TODO: Navigate based on notification data
  }
}
```

**2. Connect Notification Controller to FCM** (1 hour)
```dart
// Update: lib/app/modules/notification_permission/controllers/
Future<void> requestNotificationPermission() async {
  NotificationSettings settings = await _messaging.requestPermission(
    alert: true,
    announcement: true,
    badge: true,
    carryForward: true,
    critical: true,
    provisional: true,
    sound: true,
  );
  
  if (settings.authorizationStatus == AuthorizationStatus.denied) {
    Get.snackbar('Disabled', 'Notifications disabled');
  } else if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    String? token = await _messaging.getToken();
    // Save token to Firestore for this user
    await FirebaseFirestore.instance
      .collection('users')
      .doc(currentUserId)
      .update({'fcmToken': token});
  }
}
```

**3. Create Backend Notification Endpoint** (2 hours)
```javascript
// Create: backend/src/routes/notifications.js
router.post('/send', verifyToken, verifyAdmin, async (req, res) => {
  try {
    const { userId, title, body, data } = req.body;
    
    // Get user's FCM token
    const user = await DatabaseService.getDoc('users', userId);
    if (!user?.fcmToken) {
      return sendSuccess(res, null, 'User has no FCM token');
    }
    
    // Send via Firebase Admin
    const message = {
      notification: { title, body },
      data,
      token: user.fcmToken
    };
    
    await admin.messaging().send(message);
    return sendSuccess(res, null, 'Notification sent');
  } catch (error) {
    return handleError(res, error);
  }
});
```

**4. Test FCM** (1 hour)
```bash
# After all changes, run:
flutter clean
flutter pub get
flutter run

# In Firebase Console, send test notification to verify
```

---

## ⏳ FIX #2: IN PROGRESS - Stripe Payment Integration

### What Needs to Be Done (4-5 hours)

**1. Add Stripe Keys** (30 min)

Create `.env` files:
```bash
# backend/.env
STRIPE_SECRET_KEY=sk_test_xxxxxxxxxxxxx
STRIPE_PUBLISHABLE_KEY=pk_test_xxxxxxxxxxxxx
WEBHOOK_SECRET=whsec_xxxxxxxxxxxxx
```

```bash
# lib/config/.env
STRIPE_PUBLISHABLE_KEY=pk_test_xxxxxxxxxxxxx
```

**2. Create Stripe Service in Flutter** (1.5 hours)
```dart
// Create: lib/app/services/payment_service.dart
import 'package:flutter_stripe/flutter_stripe.dart';

class PaymentService {
  static const String _publishableKey = 'pk_test_xxxxx';
  
  static Future<void> init() async {
    Stripe.publishableKey = _publishableKey;
  }
  
  static Future<bool> processPayment({
    required String sessionBookingId,
    required double amount,
    required String trainerName,
  }) async {
    try {
      // Create payment intent on backend
      final response = await _createPaymentIntent(
        amount: (amount * 100).toInt(), // Convert to cents
        bookingId: sessionBookingId,
      );
      
      if (response == null) return false;
      
      // Present Stripe payment form
      await Stripe.instance.presentPaymentSheet(
        parameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: response['clientSecret'],
          merchantDisplayName: 'Gym Trainer App',
        ),
      );
      
      // Payment successful
      await _saveTransaction(sessionBookingId, amount, trainerName);
      return true;
      
    } catch (e) {
      debugPrint('Payment error: $e');
      return false;
    }
  }
  
  static Future<Map?> _createPaymentIntent({
    required int amount,
    required String bookingId,
  }) async {
    try {
      final response = await Dio().post(
        'http://your-backend-url/api/v1/payments/create-intent',
        data: {'amount': amount, 'bookingId': bookingId},
        options: Options(
          headers: {'Authorization': 'Bearer ${_getAuthToken()}'}
        ),
      );
      return response.data;
    } catch (e) {
      debugPrint('Create intent error: $e');
      return null;
    }
  }
}
```

**3. Create Backend Payment Endpoints** (2 hours)
```javascript
// Create: backend/src/routes/payments.js
router.post('/create-intent', verifyToken, async (req, res) => {
  try {
    const { amount, bookingId } = req.body;
    
    if (!amount || !bookingId) {
      return res.status(400).json({
        success: false,
        error: { message: 'amount and bookingId required' }
      });
    }
    
    // Create Stripe payment intent
    const paymentIntent = await stripe.paymentIntents.create({
      amount, // in cents
      currency: 'usd',
      metadata: { bookingId, userId: req.userId },
    });
    
    return sendSuccess(res, {
      clientSecret: paymentIntent.client_secret,
      intentId: paymentIntent.id,
    });
  } catch (error) {
    return handleError(res, error);
  }
});

router.post('/confirm-payment', verifyToken, async (req, res) => {
  try {
    const { bookingId, paymentIntentId } = req.body;
    
    // Verify payment intent was successful
    const paymentIntent = await stripe.paymentIntents.retrieve(paymentIntentId);
    
    if (paymentIntent.status !== 'succeeded') {
      return res.status(400).json({
        success: false,
        error: { message: 'Payment not successful' }
      });
    }
    
    // Update booking as paid
    await DatabaseService.updateDoc('bookings', bookingId, {
      paymentStatus: 'completed',
      transactionId: paymentIntentId,
      paidAt: new Date(),
      paymentMethod: 'card'
    });
    
    // Create transaction record
    await DatabaseService.createDoc('transactions', {
      userId: req.userId,
      bookingId,
      amount: paymentIntent.amount / 100,
      type: 'debit',
      status: 'completed',
      timestamp: new Date()
    });
    
    return sendSuccess(res, null, 'Payment confirmed');
  } catch (error) {
    return handleError(res, error);
  }
});
```

**4. Update BookSession Controller** (1 hour)
```dart
// Update: lib/app/modules/book_session/controllers/book_session_controller.dart
Future<void> confirmBooking() async {
  isProcessing.value = true;
  
  try {
    // Get payment service
    final paymentService = Get.find<PaymentService>();
    
    // Process payment
    final paymentSuccess = await paymentService.processPayment(
      sessionBookingId: selectedTrainerId.value,
      amount: price.value.toDouble(),
      trainerName: selectedTrainerName.value,
    );
    
    if (!paymentSuccess) {
      Get.snackbar('Payment Failed', 'Your payment could not be processed');
      return;
    }
    
    // Create booking after payment
    await createBooking();
    Get.snackbar('Booking Confirmed', 'Session booked and paid!');
    Get.back();
    
  } catch (e) {
    Get.snackbar('Error', e.toString());
  } finally {
    isProcessing.value = false;
  }
}
```

---

## ⏳ FIX #3: Connect Chat to Firestore (Real-Time)

### Current State: Mock Data Only
**File**: `lib/app/modules/messaging/controllers/message_screen_controller.dart`

### What Needs to Be Done (2-3 hours)

**1. Create Firestore Collection Index**
```json
// Add to firestore.indexes.json
{
  "collectionGroup": "messages",
  "queryScope": "COLLECTION",
  "fields": [
    {"fieldPath": "chatId", "order": "ASCENDING"},
    {"fieldPath": "timestamp", "order": "DESCENDING"}
  ]
}
```

**2. Update Firebase Rules**
```dart
// Add to firestore.rules
match /chats/{chatId} {
  allow read: if isOwner(resource.data.userId) || isOwner(resource.data.trainerId);
  allow create: if isOwner(request.auth.uid);
  
  match /messages/{messageId} {
    allow read: if isOwner(get(/databases/$(database)/documents/chats/$(chatId)).data.userId) 
                   || isOwner(get(/databases/$(database)/documents/chats/$(chatId)).data.trainerId);
    allow create: if isOwner(request.auth.uid);
  }
}
```

**3. Create Chat Service**
```dart
// Create: lib/app/services/chat_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  
  // Get or create chat session
  static Future<String> getOrCreateChat(String trainerId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw 'Not authenticated';
    
    // Check if chat exists
    final existing = await _firestore
        .collection('chats')
        .where('userId', isEqualTo: userId)
        .where('trainerId', isEqualTo: trainerId)
        .limit(1)
        .get();
    
    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }
    
    // Create new chat
    final newChat = await _firestore.collection('chats').add({
      'userId': userId,
      'trainerId': trainerId,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
    
    return newChat.id;
  }
  
  // Stream messages from Firestore
  static Stream<List<Message>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Message.fromFirestore(doc))
            .toList());
  }
  
  // Send message
  static Future<void> sendMessage({
    required String chatId,
    required String text,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw 'Not authenticated';
    
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
          'senderId': userId,
          'text': text,
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'sent',
        });
    
    // Update chat last message
    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
  }
}

class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final String status; // sent, delivered, read
  
  Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.status,
  });
  
  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'sent',
    );
  }
}
```

**4. Update Messaging Controller**
```dart
// Update: lib/app/modules/messaging/controllers/message_screen_controller.dart
import 'package:get/get.dart';
import '../../../services/chat_service.dart';

class MessagingController extends GetxController {
  final messages = <Message>[].obs;
  late String _chatId;
  late StreamSubscription _messageSubscription;
  
  @override
  void onInit() {
    super.onInit();
    _initChat();
  }
  
  Future<void> _initChat() async {
    // Get trainerId from arguments
    final trainerId = Get.arguments?['trainerId'] as String?;
    if (trainerId == null) return;
    
    try {
      // Get or create chat
      _chatId = await ChatService.getOrCreateChat(trainerId);
      
      // Listen to messages
      _messageSubscription = ChatService.getMessages(_chatId).listen((msgs) {
        messages.assignAll(msgs);
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load chat: $e');
    }
  }
  
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    
    ChatService.sendMessage(chatId: _chatId, text: text);
  }
  
  @override
  void onClose() {
    _messageSubscription.cancel();
    super.onClose();
  }
}
```

---

## 📋 NEXT STEPS - PRIORITY ORDER

### TODAY (Already Done ✅)
- [x] Add FCM and Stripe packages to pubspec.yaml
- [x] Remove unused Supabase
- [x] Initialize FCM in main.dart
- [x] Add required Android permissions

### This Week (2-3 Hours Each)
- [ ] Implement Notification Service
- [ ] Connect Book Session to Stripe payment
- [ ] Create Stripe backend endpoints
- [ ] Connect Chat to Firestore listeners

### This Weekend (2-3 Hours Each)
- [ ] Test FCM notifications end-to-end
- [ ] Test Stripe payments in sandbox
- [ ] Test real-time chat messaging

---

## 🧪 TESTING CHECKLIST

### Firebase Cloud Messaging
- [ ] Notification permissions requested on first app launch
- [ ] FCM token saved to Firestore
- [ ] Test notification sent from Firebase Console
- [ ] Notification received in foreground
- [ ] Notification received in background
- [ ] Tap notification navigates to correct screen

### Stripe Payments  
- [ ] Payment form appears when booking confirmed
- [ ] Test card number accepted: `4242 4242 4242 4242`
- [ ] Payment succeeds and booking created
- [ ] Transaction saved to Firestore
- [ ] User wallet updated
- [ ] Error handling for declined cards

### Real-Time Chat
- [ ] Messages persist in Firestore
- [ ] New messages appear instantly
- [ ] Messages marked as sent → delivered → read
- [ ] Chat history loads on screen open
- [ ] Typing indicators show (if implemented)

---

## ⚠️ COMMON ISSUES & SOLUTIONS

### FCM Not Working
```
Problem: "Unable to connect to Firebase"
Solution: 
1. Check google-services.json is downloaded
2. Verify app package name matches Firebase config
3. Ensure minSdk >= 23 (already set)
4. Check device has Google Play Services installed
```

### Stripe Payment Fails
```
Problem: "PublishableKeyNotSet"
Solution:
1. Ensure Stripe.publishableKey is set before making payment
2. Use test key (pk_test_*) not live key
3. Use test card: 4242 4242 4242 4242
```

### Chat Messages Not Syncing
```
Problem: "Messages not appearing"
Solution:
1. Check Firestore rules allow read/write
2. Verify Firestore index is deployed
3. Check chatId is correctly passed
4. Verify user is authenticated
```

---

## 📞 SUPPORT

For questions about implementation:
1. Check PROJECT_AUDIT_REPORT.md for detailed requirements
2. Review backend documentation in BACKEND_README.md
3. Contact supervisor: TOUCH NGUONCHHAY

