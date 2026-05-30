const express = require('express');
const router = express.Router();
const admin = require('firebase-admin');
const { verifyToken, handleError, sendSuccess } = require('../middleware/auth');
const DatabaseService = require('../services/database');

/**
 * POST /api/v1/notifications/send
 * Send push notification to a specific user using Firebase Admin SDK
 */
router.post('/send', verifyToken, async (req, res) => {
  try {
    const { userId, title, body, data } = req.body;

    if (!userId || !title || !body) {
      return res.status(400).json({
        success: false,
        error: {
          message: 'userId, title, and body are required',
          code: 'INVALID_REQUEST',
          status: 400
        }
      });
    }

    // Retrieve target user profile to read fcmToken
    const user = await DatabaseService.getDoc('users', userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        error: {
          message: 'Target user not found',
          code: 'NOT_FOUND',
          status: 404
        }
      });
    }

    if (!user.fcmToken) {
      return res.status(400).json({
        success: false,
        error: {
          message: 'Target user has no registered FCM token',
          code: 'TOKEN_MISSING',
          status: 400
        }
      });
    }

    // Build the payload
    const message = {
      notification: {
        title,
        body,
      },
      data: data || {},
      token: user.fcmToken,
    };

    // Send push message
    const messageId = await admin.messaging().send(message);

    // Save notification to historical records
    await DatabaseService.createDoc('notifications_history', {
      userId,
      title,
      body,
      data: data || {},
      sentAt: new Date(),
      messageId,
    });

    return sendSuccess(res, { messageId }, 'Notification sent successfully');

  } catch (error) {
    return handleError(res, error);
  }
});

module.exports = router;
