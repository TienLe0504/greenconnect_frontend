import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
// Conditional import cho web event listener
import 'package:green_connect/BLoCPattern/core/services/web_event_listener_stub.dart'
    if (dart.library.html) 'package:green_connect/BLoCPattern/core/services/web_event_listener_web.dart';
// 🔔 Local notifications cho Android notification channel
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// 🔔 FCM Service - Quản lý Firebase Cloud Messaging và Push Notifications
///
/// Chức năng:
/// - Khởi tạo FCM và request permission
/// - Lấy FCM token từ Firebase (hỗ trợ Web với vapidKey)
/// - Lưu token vào Secure Storage
/// - Tự động phát hiện device type (ANDROID/IOS/WEB)
/// - Lắng nghe notification events (foreground, background, terminated)
/// - Xóa token khi logout
///
/// 📱 Mobile: Xử lý Foreground, Background, Terminated
/// 🌐 Web: Chỉ xử lý Foreground (khi tab đang mở)
class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  /// 🔔 Flutter Local Notifications plugin (cho Android notification channel)
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _fcmTokenKey = 'fcm_token';
  static const String _deviceTypeKey = 'device_type';

  /// 🔔 Notification Channel ID - PHẢI TRÙNG với AndroidManifest.xml
  static const String _androidChannelId = 'high_importance_channel';
  static const String _androidChannelName = 'High Importance Notifications';
  static const String _androidChannelDesc =
      'This channel is used for important notifications.';

  /// 🔑 VAPID Key cho Web Push Notifications (BẮT BUỘC cho Web)
  /// Lấy từ Firebase Console > Project Settings > Cloud Messaging > Web Push certificates
  static const String _vapidKey =
      'BLDHWpr68d7FmckSYiEcqrjGdQVVIczeMJaW0owzmga2zFJbmzMtsFgdlYIkl301r42wXwinsRzOOsyFeSlGXIw';

  /// 🔑 Global Navigator Key để navigate từ background/terminated
  /// Phải được set từ MaterialApp
  static GlobalKey<NavigatorState>? navigatorKey;

  /// 🔑 Global ScaffoldMessenger Key để hiển thị SnackBar từ bất kỳ đâu
  /// Phải được set từ MaterialApp scaffoldMessengerKey
  static GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  /// Callback khi nhận notification foreground (cho UI hiển thị)
  static void Function(RemoteMessage message)? onForegroundMessage;

  /// 📢 Xin quyền thông báo
  ///
  /// Returns:
  /// - true: User đã cấp quyền (authorized hoặc provisional)
  /// - false: User từ chối quyền
  Future<bool> requestPermission() async {
    try {
      print('📢 [FCMService] Requesting notification permission...');

      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ [FCMService] User granted permission (authorized)');
        return true;
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ [FCMService] User granted provisional permission');
        return true;
      } else {
        print('❌ [FCMService] User declined permission');
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ [FCMService] Request permission error: $e');
      print('StackTrace: $stackTrace');
      return false;
    }
  }

  /// 🔑 Lấy FCM token (Đã tối ưu cho Web với Retry)
  ///
  /// Web: BẮT BUỘC truyền vapidKey + Retry 3 lần nếu Service Worker chưa sẵn sàng
  /// Mobile: Không cần vapidKey
  ///
  /// Returns:
  /// - String? FCM token
  /// - null nếu có lỗi hoặc chưa có token
  Future<String?> getToken() async {
    try {
      final startTime = DateTime.now();
      print('🔑 [FCMService] Getting FCM token... [START]');
      print(
        '⏱️ Platform: ${kIsWeb
            ? "WEB"
            : Platform.isAndroid
            ? "ANDROID"
            : "IOS"}',
      );

      // 1️⃣ Kiểm tra cache trước
      print('📦 [FCMService] Checking cache...');
      final cachedToken = await _secureStorage.read(key: _fcmTokenKey);
      if (cachedToken != null && cachedToken.isNotEmpty) {
        final duration = DateTime.now().difference(startTime).inMilliseconds;
        print(
          '✅ [FCMService] Token from cache: ${cachedToken.substring(0, 20)}... [${duration}ms]',
        );
        return cachedToken;
      }
      print('⚠️ [FCMService] No cached token found, requesting new token...');

      // 2️⃣ Xử lý riêng cho WEB - ĐƠN GIẢN HÓA VỚI SERVICE WORKER CHECK
      if (kIsWeb) {
        final permStartTime = DateTime.now();
        print('🌐 [FCMService] Web detected - Checking permission...');

        // Request quyền trước
        final hasPermission = await requestPermission();
        final permDuration = DateTime.now()
            .difference(permStartTime)
            .inMilliseconds;
        print('⏱️ [FCMService] Permission check took: ${permDuration}ms');

        if (!hasPermission) {
          print('❌ [FCMService] No notification permission - cannot get token');
          return null;
        }
        print('✅ [FCMService] Permission granted');

        // 🔥 THÊM: ĐỢI SERVICE WORKER ACTIVE TRƯỚC
        print('⏳ [FCMService] Waiting for Service Worker to be active...');
        final swWaitStart = DateTime.now();

        // Chỉ đợi 500ms vì Service Worker đã được register trong index.html
        await Future.delayed(const Duration(milliseconds: 500));

        final swWaitDuration = DateTime.now()
            .difference(swWaitStart)
            .inMilliseconds;
        print('⏱️ [FCMService] Service Worker wait time: ${swWaitDuration}ms');

        // 🔥 GỌI getToken() KHÔNG TIMEOUT
        print(
          '🔥 [FCMService] Calling getToken() (no timeout - wait for Firebase)...',
        );

        try {
          final getTokenStartTime = DateTime.now();

          final token = await _firebaseMessaging.getToken(vapidKey: _vapidKey);

          final duration = DateTime.now()
              .difference(getTokenStartTime)
              .inMilliseconds;

          if (token != null) {
            print(
              '✅ [FCMService] SUCCESS! Token: ${token.substring(0, 30)}... (${duration}ms)',
            );
            await _saveTokenToStorage(token);
            final totalDuration = DateTime.now()
                .difference(startTime)
                .inMilliseconds;
            print('✅ [FCMService] TOTAL SUCCESS: ${totalDuration}ms');
            return token;
          } else {
            print('❌ [FCMService] Token is NULL after ${duration}ms');
            return null;
          }
        } catch (e) {
          print('❌ [FCMService] Exception: $e');
          print('💡 Check: VAPID key, Service Worker, Browser settings');
          return null;
        }
      }

      // 3️⃣ Xử lý cho Mobile (Android/iOS) - Giữ nguyên logic cũ
      print('📱 [FCMService] Platform: MOBILE - No vapidKey needed');
      print('🔑 [FCMService] Calling Firebase getToken()...');

      final getTokenStartTime = DateTime.now();
      final token = await _firebaseMessaging.getToken();
      final getTokenDuration = DateTime.now()
          .difference(getTokenStartTime)
          .inMilliseconds;

      print('⏱️ [FCMService] Firebase getToken() took: ${getTokenDuration}ms');

      if (token != null) {
        print(
          '✅ [FCMService] New token from Firebase (Mobile): ${token.substring(0, 20)}...',
        );
        await _saveTokenToStorage(token);
      } else {
        print('⚠️ [FCMService] Failed to get token from Firebase (Mobile)');
      }

      final totalDuration = DateTime.now().difference(startTime).inMilliseconds;
      print('⏱️ [FCMService] Total time: ${totalDuration}ms');

      return token;
    } catch (e, stackTrace) {
      print('❌ [FCMService] Get token error: $e');
      print('StackTrace: $stackTrace');
      return null;
    }
  }

  /// 🚀 Khởi tạo FCM và pre-fetch token (Gọi ở main.dart)
  ///
  /// Mục đích: Lấy token TRƯỚC khi user login để tránh chờ đợi
  ///
  /// Flow:
  /// 1. Kiểm tra permission status
  /// 2. Trên Web: REQUEST PERMISSION NGAY để pre-fetch token
  /// 3. Trên Mobile: Chỉ pre-fetch nếu đã có permission
  /// 4. Setup notification handlers
  /// 5. Listen token refresh
  Future<void> initialize() async {
    try {
      print('');
      print('🚀 ═══════════════════════════════════════════════════════════');
      print('🚀 [FCMService] INITIALIZING FCM SERVICE...');
      print('🚀 ═══════════════════════════════════════════════════════════');

      // 🔔 ANDROID: Tạo notification channel TRƯỚC (BẮT BUỘC cho Android 8.0+)
      // Nếu không có channel, push notification sẽ KHÔNG hiển thị khi app terminated
      if (!kIsWeb) {
        await _createAndroidNotificationChannel();
      }

      // 1️⃣ Kiểm tra permission status HIỆN TẠI
      final settings = await _firebaseMessaging.getNotificationSettings();
      final authStatus = settings.authorizationStatus;

      print('🔍 [FCMService] Current permission status: $authStatus');

      if (kIsWeb) {
        // 🌐 WEB: REQUEST PERMISSION NGAY để pre-fetch token
        print('🌐 [FCMService] Web platform - Requesting permission NOW...');

        final hasPermission = await requestPermission();

        if (hasPermission) {
          print('✅ [FCMService] Permission granted - Pre-fetching token...');

          // ⚠️ QUAN TRỌNG: Xóa cache để lấy token mới
          await _secureStorage.delete(key: _fcmTokenKey);
          print('🗑️ [FCMService] Cleared cached token to get fresh one');

          final token = await getToken();

          if (token != null) {
            print('');
            print(
              '🔑 ═══════════════════════════════════════════════════════════',
            );
            print('🔑 [FCMService] YOUR FCM TOKEN (copy this):');
            print('🔑 $token');
            print(
              '🔑 ═══════════════════════════════════════════════════════════',
            );
            print('');
            print(
              '💡 [FCMService] Token ready for INSTANT use when user clicks Login',
            );
          } else {
            print('⚠️ [FCMService] Pre-fetch failed, will retry on login');
          }
        } else {
          print(
            '❌ [FCMService] Permission denied - token will be NULL on login',
          );
        }
      } else {
        // 📱 MOBILE: Request permission nếu chưa có, sau đó pre-fetch token
        if (authStatus == AuthorizationStatus.authorized) {
          print(
            '✅ [FCMService] Permission already granted - Pre-fetching token...',
          );

          final token = await getToken();

          if (token != null) {
            print('');
            print(
              '🔑 ═══════════════════════════════════════════════════════════',
            );
            print('🔑 [FCMService] YOUR FCM TOKEN:');
            print('🔑 $token');
            print(
              '🔑 ═══════════════════════════════════════════════════════════',
            );
            print('');
          } else {
            print('⚠️ [FCMService] Pre-fetch failed, will retry on login');
          }
        } else {
          // 🆕 REQUEST PERMISSION NGAY cho background/terminated notifications
          print(
            '📱 [FCMService] Mobile platform - Requesting permission NOW...',
          );

          final hasPermission = await requestPermission();

          if (hasPermission) {
            print('✅ [FCMService] Permission granted - Pre-fetching token...');

            final token = await getToken();

            if (token != null) {
              print('');
              print(
                '🔑 ═══════════════════════════════════════════════════════════',
              );
              print('🔑 [FCMService] YOUR FCM TOKEN:');
              print('🔑 $token');
              print(
                '🔑 ═══════════════════════════════════════════════════════════',
              );
              print('');
              print(
                '💡 [FCMService] Token ready - Background/Terminated notifications ENABLED',
              );
            } else {
              print('⚠️ [FCMService] Pre-fetch failed, will retry on login');
            }
          } else {
            print(
              '❌ [FCMService] Permission denied - Only foreground notifications will work',
            );
            print(
              '💡 [FCMService] User can enable later in device Settings > Apps > GreenConnect > Notifications',
            );
          }
        }
      }

      // 2️⃣ Setup notification handlers (cho foreground/background notifications)
      setupNotificationHandlers();

      // 3️⃣ Listen token refresh để update cache
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        print('');
        print('🔄 ═══════════════════════════════════════════════════════════');
        print('🔄 [FCMService] TOKEN REFRESHED!');
        print('🔄 New Token: $newToken');
        print('🔄 ═══════════════════════════════════════════════════════════');
        print('');
        _saveTokenToStorage(newToken);
        // TODO: Gửi token mới lên server nếu user đã đăng nhập
      });

      // 4️⃣ WEB ONLY: Listen for background messages from Service Worker
      if (kIsWeb) {
        _setupWebBackgroundMessageListener();
      }

      print('');
      print('✅ ═══════════════════════════════════════════════════════════');
      print('✅ [FCMService] INITIALIZATION COMPLETE');
      print('✅ [FCMService] Foreground listener is ACTIVE');
      if (kIsWeb) {
        print('✅ [FCMService] Web background message listener is ACTIVE');
      }
      print('✅ [FCMService] Waiting for notifications...');
      print('✅ ═══════════════════════════════════════════════════════════');
      print('');
    } catch (e, stackTrace) {
      print('❌ [FCMService] Initialize error: $e');
      print('StackTrace: $stackTrace');
    }
  }

  /// 🔔 Tạo Android Notification Channel (BẮT BUỘC cho Android 8.0+ / API 26+)
  ///
  /// Channel ID PHẢI TRÙNG với giá trị trong AndroidManifest.xml:
  /// <meta-data android:name="com.google.firebase.messaging.default_notification_channel_id"
  ///            android:value="high_importance_channel" />
  ///
  /// Nếu không có channel này, push notification sẽ KHÔNG hiển thị khi app terminated/background
  Future<void> _createAndroidNotificationChannel() async {
    try {
      print('🔔 [FCMService] Creating Android notification channel...');

      // 📱 Chỉ tạo trên Android
      if (!Platform.isAndroid) {
        print('ℹ️ [FCMService] Not Android - skipping channel creation');
        return;
      }

      // Khởi tạo flutter_local_notifications với settings cơ bản
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);

      await _flutterLocalNotificationsPlugin.initialize(initializationSettings);

      // 🔔 Tạo notification channel với MAX importance (đổi từ HIGH -> MAX)
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        _androidChannelId, // ID phải trùng với AndroidManifest.xml
        _androidChannelName,
        description: _androidChannelDesc,
        importance:
            Importance.max, // 🔥 ĐỔI THÀNH MAX để đảm bảo heads-up notification
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      // Đăng ký channel với Android system
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);

      print(
        '✅ [FCMService] Android notification channel created: $_androidChannelId',
      );
      print('   - Name: $_androidChannelName');
      print('   - Importance: MAX'); // 🔥 Cập nhật log
      print('   - Sound: ON');
      print('   - Vibration: ON');
    } catch (e, stackTrace) {
      print('❌ [FCMService] Failed to create notification channel: $e');
      print('   StackTrace: $stackTrace');
    }
  }

  /// 💾 Lưu token vào Secure Storage
  Future<void> _saveTokenToStorage(String token) async {
    try {
      await _secureStorage.write(key: _fcmTokenKey, value: token);
      print('✅ [FCMService] Token saved to storage');
    } catch (e) {
      print('❌ [FCMService] Save token error: $e');
    }
  }

  /// 🗑️ Xóa token khỏi storage (khi logout)
  Future<void> clearToken() async {
    try {
      print('🗑️ [FCMService] Clearing token...');
      // 1. Xóa khỏi bộ nhớ đệm của App
      await _secureStorage.delete(key: _fcmTokenKey);

      // 2. ⚠️ QUAN TRỌNG: Không xóa deleteToken() trên Web
      // Trên Web, việc xóa token sẽ hủy đăng ký Service Worker,
      // khiến lần đăng nhập tiếp theo bị fail hoặc null do chưa kịp đăng ký lại.
      // Chỉ xóa trên Mobile để đảm bảo tính riêng tư thiết bị.
      if (!kIsWeb) {
        await _firebaseMessaging.deleteToken();
        print('✅ [FCMService] Firebase Instance Token deleted (Mobile only)');
      } else {
        print(
          '⚠️ [FCMService] Skipped deleteToken() on Web to preserve Service Worker registration',
        );
      }

      print('✅ [FCMService] Token cleared from storage');
    } catch (e) {
      print('❌ [FCMService] Clear token error: $e');
    }
  }

  /// 📱 Tự động phát hiện device type
  ///
  /// Returns:
  /// - 'WEB' nếu chạy trên web
  /// - 'ANDROID' nếu chạy trên Android
  /// - 'IOS' nếu chạy trên iOS
  String getDeviceType() {
    if (kIsWeb) {
      return 'WEB';
    } else if (Platform.isAndroid) {
      return 'ANDROID';
    } else if (Platform.isIOS) {
      return 'IOS';
    }
    return 'WEB'; // Default fallback
  }

  /// 💾 Lưu device type vào storage
  Future<void> saveDeviceType() async {
    try {
      final deviceType = getDeviceType();
      await _secureStorage.write(key: _deviceTypeKey, value: deviceType);
      print('✅ [FCMService] Device type saved: $deviceType');
    } catch (e) {
      print('❌ [FCMService] Save device type error: $e');
    }
  }

  /// 📱 Lấy device type từ storage
  Future<String> getStoredDeviceType() async {
    try {
      final deviceType = await _secureStorage.read(key: _deviceTypeKey);
      return deviceType ?? getDeviceType();
    } catch (e) {
      print('❌ [FCMService] Get stored device type error: $e');
      return getDeviceType();
    }
  }

  /// 🔍 DEBUG: Kiểm tra trạng thái FCM (gọi để debug khi notification không hoạt động)
  Future<void> debugFCMStatus() async {
    print('');
    print('🔍 ═══════════════════════════════════════════════════════════');
    print('🔍 [FCMService] DEBUG FCM STATUS');
    print('🔍 ═══════════════════════════════════════════════════════════');

    // 1. Platform
    final platform = kIsWeb ? 'WEB' : (Platform.isAndroid ? 'ANDROID' : 'IOS');
    print('📱 Platform: $platform');

    // 2. Permission status
    final settings = await _firebaseMessaging.getNotificationSettings();
    print('🔐 Permission Status: ${settings.authorizationStatus}');
    print('   - Alert: ${settings.alert}');
    print('   - Sound: ${settings.sound}');
    print('   - Badge: ${settings.badge}');

    // 3. FCM Token
    final cachedToken = await _secureStorage.read(key: _fcmTokenKey);
    if (cachedToken != null) {
      print('🔑 Cached FCM Token: ${cachedToken.substring(0, 50)}...');
      print('   Token Length: ${cachedToken.length}');
    } else {
      print('⚠️ Cached FCM Token: NULL - CHƯA CÓ TOKEN!');
    }

    // 4. Try get fresh token
    try {
      final freshToken = await _firebaseMessaging.getToken();
      if (freshToken != null) {
        print('🔑 Fresh FCM Token: ${freshToken.substring(0, 50)}...');
        print('   Token Length: ${freshToken.length}');
      } else {
        print('❌ Fresh FCM Token: NULL - LỖI LẤY TOKEN!');
      }
    } catch (e) {
      print('❌ Error getting fresh token: $e');
    }

    // 5. APNS Token (iOS only)
    if (!kIsWeb && Platform.isIOS) {
      final apnsToken = await _firebaseMessaging.getAPNSToken();
      print('🍎 APNS Token: ${apnsToken ?? "NULL"}');
    }

    print('🔍 ═══════════════════════════════════════════════════════════');
    print('');
  }

  /// 🌐 WEB ONLY: Setup listener for background messages from Service Worker
  ///
  /// Service Worker gửi postMessage khi nhận được background notification.
  /// index.html listen và dispatch custom event 'fcm-background-message'.
  /// Method này listen custom event đó và emit vào NotificationEventBus.
  void _setupWebBackgroundMessageListener() {
    if (!kIsWeb) return;

    print('');
    print('🌐 ═══════════════════════════════════════════════════════════');
    print('🌐 [FCMService] Setting up Web Background Message Listener...');
    print('🌐 [FCMService] Will listen for: fcm-background-message events');
    print('🌐 ═══════════════════════════════════════════════════════════');
    print('');

    try {
      // Sử dụng function từ conditional import
      registerWebBackgroundMessageListener((Map<String, dynamic> payload) {
        try {
          print('');
          print(
            '📥 ═══════════════════════════════════════════════════════════',
          );
          print(
            '📥 [FCMService] RECEIVED BACKGROUND MESSAGE FROM SERVICE WORKER!',
          );
          print('📥 [FCMService] Payload: $payload');
          print(
            '📥 ═══════════════════════════════════════════════════════════',
          );
          print('');

          // Extract notification info
          final notification =
              payload['notification'] as Map<String, dynamic>? ?? {};
          final data = payload['data'] as Map<String, dynamic>? ?? {};

          print('📥 [FCMService] Notification Title: ${notification['title']}');
          print('📥 [FCMService] Notification Body: ${notification['body']}');
          print('📥 [FCMService] Data: $data');

          // 🚌 EMIT EVENT VÀO EVENT BUS (để các UI component listen)
          NotificationEventBus().emit(
            NotificationEvent(
              type: NotificationEventType.received,
              title: notification['title']?.toString() ?? '',
              body: notification['body']?.toString() ?? '',
              data: data.map(
                (key, value) => MapEntry(key, value?.toString() ?? ''),
              ),
            ),
          );

          print('✅ [FCMService] Background message emitted to EventBus!');
        } catch (e) {
          print('❌ [FCMService] Error processing background message: $e');
        }
      });

      print('✅ [FCMService] Web background message listener REGISTERED');
    } catch (e) {
      print('❌ [FCMService] Failed to setup web background listener: $e');
    }
  }

  /// 🔔 Setup notification handlers
  ///
  /// Lắng nghe các sự kiện notification:
  /// 🌐 WEB: Chỉ xử lý Foreground (khi tab đang mở)
  /// 📱 MOBILE: Xử lý cả 3 trạng thái:
  ///   1. onMessage: App đang mở (foreground) - Hiển thị alert/snackbar
  ///   2. onMessageOpenedApp: User tap vào notification (background)
  ///   3. getInitialMessage: App mở từ terminated state
  ///
  /// Action handling:
  /// - Nếu data.action == 'OPEN_HOME' → Navigate đến HomeScreen (Mobile only)
  void setupNotificationHandlers() {
    try {
      print('🔔 [FCMService] Setting up notification handlers...');
      print('🔔 [FCMService] Platform: ${kIsWeb ? "WEB" : "MOBILE"}');

      // ═══════════════════════════════════════════════════════════════
      // 1️⃣ FOREGROUND: App đang mở - Áp dụng cho CẢ WEB và MOBILE
      // ═══════════════════════════════════════════════════════════════
      print('🔔 [FCMService] Registering onMessage listener...');

      FirebaseMessaging.onMessage.listen(
        (RemoteMessage message) {
          print('');
          print(
            '📬 [FCMService] ════════════ FOREGROUND NOTIFICATION ════════════',
          );
          print('📬 [FCMService] Platform: ${kIsWeb ? "WEB" : "MOBILE"}');
          print(
            '📬 [FCMService] Title: ${message.notification?.title ?? "N/A"}',
          );
          print('📬 [FCMService] Body: ${message.notification?.body ?? "N/A"}');
          print('📬 [FCMService] Data: ${message.data}');
          print('📬 [FCMService] Message ID: ${message.messageId}');
          print('📬 [FCMService] Sent Time: ${message.sentTime}');
          print('📬 [FCMService] From: ${message.from}');
          print('📬 [FCMService] Category: ${message.category}');
          print('📬 [FCMService] CollapseKey: ${message.collapseKey}');
          print(
            '📬 [FCMService] ContentAvailable: ${message.contentAvailable}',
          );
          print('📬 [FCMService] MutableContent: ${message.mutableContent}');
          print(
            '📬 [FCMService] ═══════════════════════════════════════════════════',
          );
          print('');

          // 🚌 EMIT EVENT VÀO EVENT BUS (để các UI component listen)
          NotificationEventBus().emitFromRemoteMessage(
            message,
            type: NotificationEventType.received,
          );

          // Gọi callback nếu có (để UI xử lý hiển thị)
          if (onForegroundMessage != null) {
            print('📬 [FCMService] Calling onForegroundMessage callback...');
            onForegroundMessage!(message);
          } else {
            print('📬 [FCMService] No onForegroundMessage callback registered');
          }

          // Hiển thị SnackBar nếu có navigatorKey
          _showForegroundNotification(message);
        },
        onError: (error) {
          print('❌ [FCMService] onMessage ERROR: $error');
        },
        onDone: () {
          print('⚠️ [FCMService] onMessage stream CLOSED');
        },
      );

      print('✅ [FCMService] Foreground handler registered (Web + Mobile)');

      // ═══════════════════════════════════════════════════════════════
      // 2️⃣ & 3️⃣ BACKGROUND/TERMINATED: Chỉ áp dụng cho MOBILE
      // ═══════════════════════════════════════════════════════════════
      if (!kIsWeb) {
        print('📱 [FCMService] Setting up Mobile-only handlers...');

        // 2️⃣ BACKGROUND: User tap vào notification khi app ở background
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          print('');
          print(
            '🔔 [FCMService] ════════════ BACKGROUND - USER TAPPED ════════════',
          );
          print(
            '🔔 [FCMService] Title: ${message.notification?.title ?? "N/A"}',
          );
          print('🔔 [FCMService] Body: ${message.notification?.body ?? "N/A"}');
          print('🔔 [FCMService] Data: ${message.data}');
          print('🔔 [FCMService] Action: ${message.data['action'] ?? "N/A"}');
          print(
            '🔔 [FCMService] ═══════════════════════════════════════════════════',
          );
          print('');

          // Xử lý action
          _handleNotificationAction(message, 'BACKGROUND');
        });

        print('✅ [FCMService] Background handler registered (Mobile only)');

        // 3️⃣ TERMINATED: App mở từ notification khi đã đóng hoàn toàn
        _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
          if (message != null) {
            print('');
            print(
              '🚀 [FCMService] ════════════ TERMINATED - APP OPENED ════════════',
            );
            print(
              '🚀 [FCMService] Title: ${message.notification?.title ?? "N/A"}',
            );
            print(
              '🚀 [FCMService] Body: ${message.notification?.body ?? "N/A"}',
            );
            print('🚀 [FCMService] Data: ${message.data}');
            print('🚀 [FCMService] Action: ${message.data['action'] ?? "N/A"}');
            print(
              '🚀 [FCMService] ═══════════════════════════════════════════════════',
            );
            print('');

            // Delay để đảm bảo app đã init xong
            Future.delayed(const Duration(milliseconds: 500), () {
              _handleNotificationAction(message, 'TERMINATED');
            });
          } else {
            print('ℹ️ [FCMService] No initial message (app opened normally)');
          }
        });

        print('✅ [FCMService] Terminated handler registered (Mobile only)');
      } else {
        print(
          '🌐 [FCMService] Web platform - Background/Terminated handlers skipped',
        );
        print('🌐 [FCMService] Web only handles foreground notifications');
      }

      print('✅ [FCMService] All notification handlers setup complete');
    } catch (e, stackTrace) {
      print('❌ [FCMService] Setup handlers error: $e');
      print('StackTrace: $stackTrace');
    }
  }

  /// 📱 Xử lý action từ notification data (Mobile only)
  ///
  /// Nếu data.action == 'OPEN_HOME' → Navigate đến HomeScreen
  void _handleNotificationAction(RemoteMessage message, String source) {
    final action = message.data['action'];

    print('🎯 [FCMService] _handleNotificationAction called');
    print('🎯 [FCMService] Source: $source');
    print('🎯 [FCMService] Action: $action');
    print('🎯 [FCMService] NavigatorKey available: ${navigatorKey != null}');
    print(
      '🎯 [FCMService] NavigatorKey.currentState: ${navigatorKey?.currentState}',
    );

    if (action == 'OPEN_HOME') {
      print(
        '🏠 [FCMService] Action is OPEN_HOME - Navigating to HomeScreen...',
      );

      if (navigatorKey?.currentState != null) {
        // Push to HomeScreen (route '/' in MobileRouter)
        navigatorKey!.currentState!.pushNamedAndRemoveUntil(
          '/', // MobileRouter.home
          (route) => false, // Remove all previous routes
        );
        print('✅ [FCMService] Successfully navigated to HomeScreen');
      } else {
        print(
          '❌ [FCMService] Cannot navigate - navigatorKey.currentState is null',
        );
        print(
          '💡 [FCMService] Make sure to set FCMService.navigatorKey in MaterialApp',
        );
      }
    } else {
      print(
        'ℹ️ [FCMService] Unknown action: $action - No navigation performed',
      );
      // Có thể thêm các action khác ở đây
      // Ví dụ:
      // if (action == 'OPEN_ORDER') {
      //   navigatorKey?.currentState?.pushNamed('/order/${message.data['orderId']}');
      // }
    }
  }

  /// 📬 Hiển thị thông báo foreground (SnackBar)
  ///
  /// 🌐 WEB: KHÔNG hiển thị SnackBar - chỉ emit event để CustomerNotificationBell xử lý
  /// 📱 MOBILE: KHÔNG hiển thị SnackBar - chỉ emit event để MobileNotificationBell
  ///           xử lý (rung chuông + chấm đỏ). Vì mobile đã có local notification.
  void _showForegroundNotification(RemoteMessage message) {
    // 📱 MOBILE: Không hiển thị SnackBar, chỉ emit event
    // MobileNotificationBell sẽ xử lý việc hiển thị chấm đỏ + rung chuông
    if (!kIsWeb) {
      print(
        '📱 [FCMService] Mobile: Skip SnackBar - MobileNotificationBell handles UI',
      );
      print('📱 [FCMService] Bell animation + red badge will be shown instead');
      return;
    }

    // 🌐 WEB: KHÔNG hiển thị SnackBar - CustomerNotificationBell sẽ xử lý
    final title = message.notification?.title ?? 'Thông báo mới';
    final body = message.notification?.body ?? '';

    print(
      '🌐 [FCMService] Web: Skip SnackBar - CustomerNotificationBell handles UI',
    );
    print('🔔 [FCMService] Bell animation + red badge will be shown instead');
    print('📬 [FCMService] Notification received: $title - $body');

    // ✅ Event đã được emit ở onMessage listener - không cần làm gì thêm
  }
}
