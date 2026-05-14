# 🔗 Integration Guide - Backend & API

Panduan integrasi dengan backend server untuk mengirim push notifications.

## 📋 Overview

Flow keseluruhan:

1. **Model AI / Sensor** → Detect activity
2. **Backend API** → Process & prepare notification data
3. **Send via FCM** → Firebase Cloud Messaging
4. **Mobile App** → Receive & display notification

---

## 🔧 Backend Setup (NodeJS Example)

### Instalasi Dependencies

```bash
npm install firebase-admin express dotenv cors
```

### Implementasi Backend Server

**`server.js`**

```javascript
const admin = require("firebase-admin");
const express = require("express");
const cors = require("cors");
require("dotenv").config();

const app = express();
app.use(cors());
app.use(express.json());

// Initialize Firebase Admin SDK
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: "https://mobile-skripsi.firebaseio.com",
});

const db = admin.firestore();
const messaging = admin.messaging();

// ===== ENDPOINTS =====

// 1. Send notification ke specific user by FCM token
app.post("/api/send-notification", async (req, res) => {
  try {
    const {
      fcmToken,
      title,
      body,
      imageUrl,
      notificationType,
      userId,
      notificationId,
    } = req.body;

    // Validate
    if (!fcmToken || !title || !body) {
      return res.status(400).json({
        success: false,
        message: "Missing required fields",
      });
    }

    // Payload untuk FCM
    const message = {
      notification: {
        title: title,
        body: body,
        imageUrl: imageUrl || undefined,
      },
      data: {
        notificationId: notificationId,
        userId: userId,
        notificationType: notificationType || "alert",
        timestamp: new Date().toISOString(),
      },
      token: fcmToken,
    };

    // Send notification via FCM
    const response = await messaging.send(message);

    // Log ke console
    console.log(`✅ Notification sent: ${response}`);

    // Save ke Firestore untuk record
    if (userId && notificationId) {
      await db
        .collection("notifications")
        .doc(notificationId)
        .set({
          id: notificationId,
          userId: userId,
          title: title,
          description: body,
          imageUrl: imageUrl,
          timestamp: new Date().toISOString(),
          isRead: false,
          notificationType: notificationType || "alert",
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
          sentVia: "fcm",
        });
    }

    res.json({
      success: true,
      message: "Notification sent successfully",
      response: response,
    });
  } catch (error) {
    console.error("Error sending notification:", error);
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
});

// 2. Send ke multiple users (topic subscription)
app.post("/api/send-to-topic", async (req, res) => {
  try {
    const { topic, title, body, imageUrl, notificationType } = req.body;

    if (!topic || !title || !body) {
      return res.status(400).json({
        success: false,
        message: "Missing required fields",
      });
    }

    const message = {
      notification: {
        title: title,
        body: body,
        imageUrl: imageUrl,
      },
      data: {
        notificationType: notificationType || "alert",
        timestamp: new Date().toISOString(),
      },
      topic: topic,
    };

    const response = await messaging.send(message);

    res.json({
      success: true,
      message: `Notification sent to topic '${topic}'`,
      response: response,
    });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
});

// 3. Get user FCM tokens
app.get("/api/user/:userId/tokens", async (req, res) => {
  try {
    const { userId } = req.params;

    const userDoc = await db.collection("users").doc(userId).get();

    if (!userDoc.exists) {
      return res.status(404).json({
        success: false,
        message: "User not found",
      });
    }

    const fcmToken = userDoc.data().fcmToken;

    res.json({
      success: true,
      userId: userId,
      fcmToken: fcmToken,
    });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
});

// 4. Get all notifications for user
app.get("/api/notifications/:userId", async (req, res) => {
  try {
    const { userId } = req.params;

    const snapshot = await db
      .collection("notifications")
      .where("userId", "==", userId)
      .orderBy("timestamp", "desc")
      .limit(50)
      .get();

    const notifications = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.json({
      success: true,
      count: notifications.length,
      notifications: notifications,
    });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
});

// 5. Health check
app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    timestamp: new Date().toISOString(),
  });
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});
```

### Environment Variables (`.env`)

```env
# Firebase Admin SDK
FIREBASE_PROJECT_ID=mobile-skripsi
FIREBASE_PRIVATE_KEY=-----BEGIN PRIVATE KEY-----\n...
FIREBASE_CLIENT_EMAIL=firebase-adminsdk@...iam.gserviceaccount.com

# Server
PORT=3000
NODE_ENV=development
```

### Deploy (Contoh: Heroku)

```bash
# Login ke Heroku
heroku login

# Create app
heroku create mobile-skripsi-backend

# Set environment variables
heroku config:set FIREBASE_PROJECT_ID=mobile-skripsi
heroku config:set FIREBASE_PRIVATE_KEY="..."

# Deploy
git push heroku main

# Check logs
heroku logs --tail
```

---

## 🤖 AI Detection Integration (Python Example)

**`detection_service.py`** - Contoh integrasi dengan model AI

```python
import requests
import json
from datetime import datetime
import uuid

# Constants
BACKEND_API_URL = "http://localhost:3000"  # atau URL production
NOTIFICATION_TYPE_DANGER = "danger_detected"

class DetectionNotificationService:
    """Service untuk handle detections dan kirim notifications"""

    def __init__(self, api_url):
        self.api_url = api_url

    def send_notification(self, user_id, fcm_token, detection_result):
        """
        Send notification ketika ada detection

        Args:
            user_id: Firebase user ID
            fcm_token: FCM token untuk target user
            detection_result: Object dengan detection info
                - confidence: float (0-1)
                - object_type: str (person, weapon, etc)
                - image_url: str (URL ke image frame)
                - location: str (lokasi kamera)
        """
        try:
            notification_id = str(uuid.uuid4())

            # Prepare notification data
            notification_data = {
                'fcmToken': fcm_token,
                'userId': user_id,
                'notificationId': notification_id,
                'title': self._get_notification_title(detection_result),
                'body': self._get_notification_body(detection_result),
                'imageUrl': detection_result.get('image_url'),
                'notificationType': NOTIFICATION_TYPE_DANGER
            }

            # Send ke backend API
            response = requests.post(
                f"{self.api_url}/api/send-notification",
                json=notification_data,
                headers={'Content-Type': 'application/json'}
            )

            if response.status_code == 200:
                result = response.json()
                print(f"✅ Notification sent: {result}")
                return True
            else:
                print(f"❌ Error: {response.text}")
                return False

        except Exception as e:
            print(f"❌ Exception: {str(e)}")
            return False

    def _get_notification_title(self, detection_result):
        """Generate notification title based on detection"""
        object_type = detection_result.get('object_type', 'object')
        confidence = detection_result.get('confidence', 0)

        if confidence > 0.8:
            return f"⚠️ {object_type.upper()} DETECTED (High confidence)"
        elif confidence > 0.6:
            return f"🔔 Possible {object_type} detected"
        else:
            return "📌 Activity detected"

    def _get_notification_body(self, detection_result):
        """Generate notification body"""
        location = detection_result.get('location', 'Unknown area')
        time = datetime.now().strftime('%H:%M:%S')
        confidence = detection_result.get('confidence', 0)

        return f"{location} at {time} (Confidence: {confidence*100:.1f}%)"


# Usage Example
if __name__ == "__main__":
    # Initialize service
    notification_service = DetectionNotificationService(
        api_url=BACKEND_API_URL
    )

    # Example detection result dari AI model
    detection_result = {
        'object_type': 'person_with_weapon',
        'confidence': 0.92,
        'image_url': 'https://storage.firebase.../frame.jpg',
        'location': 'Main Gate Camera 1',
        'timestamp': datetime.now().isoformat()
    }

    # Send notification
    user_id = "user123"
    fcm_token = "eC0q...xyz"  # Dari database

    notification_service.send_notification(
        user_id=user_id,
        fcm_token=fcm_token,
        detection_result=detection_result
    )
```

---

## 📱 Mobile App Integration

### Get User FCM Token & Save to Backend

**`lib/services/api_service.dart`** (New file)

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String BASE_URL = 'http://your-backend-url.com';

  // Get FCM token dari device
  static Future<String?> getFcmToken() async {
    // Implemented in FcmService
  }

  // Register device ke backend
  static Future<bool> registerDevice({
    required String userId,
    required String fcmToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$BASE_URL/api/devices/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'fcmToken': fcmToken,
          'platform': 'mobile',
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Register device error: $e');
      return false;
    }
  }
}
```

### Update main.dart untuk register device

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService().initialize();
  await FcmService().initialize();

  // Get & register FCM token
  _registerFcmToken();

  runApp(const MyApp());
}

Future<void> _registerFcmToken() async {
  final fcmService = FcmService();
  final token = await fcmService.getToken();

  if (token != null) {
    // Register ke backend (optional)
    // await ApiService.registerDevice(...);
  }
}
```

---

## 🧪 Testing Endpoints

### Using cURL

```bash
# Test send notification
curl -X POST http://localhost:3000/api/send-notification \
  -H "Content-Type: application/json" \
  -d '{
    "fcmToken": "eC0q...xyz",
    "userId": "user123",
    "title": "⚠️ Danger Detected",
    "body": "Suspicious activity at Main Gate",
    "imageUrl": "https://example.com/image.jpg",
    "notificationType": "danger_detected"
  }'

# Get user notifications
curl http://localhost:3000/api/notifications/user123

# Health check
curl http://localhost:3000/health
```

### Using Postman

1. Import collection atau create requests untuk:
   - POST `/api/send-notification`
   - POST `/api/send-to-topic`
   - GET `/api/notifications/:userId`
   - GET `/health`

2. Test dengan sample data

---

## 🔐 Security Best Practices

### Backend Security

1. **API Authentication**

```javascript
// Use Firebase Admin Auth
const verifyIdToken = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(" ")[1];
    const decodedToken = await admin.auth().verifyIdToken(token);
    req.userId = decodedToken.uid;
    next();
  } catch (error) {
    res.status(401).json({ error: "Unauthorized" });
  }
};

app.post("/api/send-notification", verifyIdToken, async (req, res) => {
  // Only allow sending to own notifications
  if (req.body.userId !== req.userId) {
    return res.status(403).json({ error: "Forbidden" });
  }
  // ...
});
```

2. **Rate Limiting**

```javascript
const rateLimit = require("express-rate-limit");

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
});

app.use("/api/", limiter);
```

3. **Input Validation**

```javascript
const { body, validationResult } = require("express-validator");

app.post(
  "/api/send-notification",
  body("title").trim().isLength({ min: 1, max: 200 }),
  body("body").trim().isLength({ min: 1, max: 1000 }),
  body("fcmToken").trim().isLength({ min: 1 }),
  (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }
    // Process...
  },
);
```

---

## 📊 Monitoring & Logging

### Firebase Monitoring

1. Buka Firebase Console
2. **Cloud Messaging** → **Logs**
3. Monitor delivery rate & errors

### Backend Logging

```javascript
// Winston logger (Recommended)
const winston = require("winston");

const logger = winston.createLogger({
  level: "info",
  format: winston.format.json(),
  transports: [
    new winston.transports.File({ filename: "error.log", level: "error" }),
    new winston.transports.File({ filename: "combined.log" }),
  ],
});

// Usage
logger.info("Notification sent", { userId, fcmToken, response });
logger.error("Send error", { error: error.message });
```

---

## 🚀 Production Deployment Checklist

- [ ] Backend API di-deploy ke production server
- [ ] SSL/HTTPS enabled
- [ ] Environment variables di-set dengan proper
- [ ] Rate limiting enabled
- [ ] Input validation implemented
- [ ] Error logging setup
- [ ] Database backups automated
- [ ] FCM credentials aman (service account key)
- [ ] API documentation updated
- [ ] Test all endpoints thoroughly

---

## 📞 Troubleshooting

| Issue                       | Solution                                   |
| --------------------------- | ------------------------------------------ |
| Invalid FCM token           | Pastikan token fresh & match di database   |
| Notification tidak terkirim | Check backend logs & FCM error response    |
| 401 Unauthorized            | Verify Firebase auth token                 |
| 429 Too Many Requests       | Implement retry dengan exponential backoff |

---

## 📖 References

- [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup)
- [FCM Send Message API](https://firebase.google.com/docs/cloud-messaging/send-message)
- [Express.js Documentation](https://expressjs.com/)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/overview)
