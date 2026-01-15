// --- Bắt đầu file web/firebase-messaging-sw.js ---

// 🔥 QUAN TRỌNG: Dùng phiên bản Firebase 10.x (mới nhất và ổn định)
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js");

// 🔍 LOG THÔNG TIN SERVICE WORKER ĐỂ DEBUG
console.log('🚀 [firebase-messaging-sw.js] Service Worker script loaded');
console.log('🔍 [firebase-messaging-sw.js] Self origin:', self.location.origin);
console.log('🔍 [firebase-messaging-sw.js] Self scope:', self.registration?.scope);

// Cấu hình Firebase (Lấy từ phần 'web' trong file dart của bạn)
const firebaseConfig = {
  apiKey: "AIzaSyDJHy3p3uN204HJ5yxI2-eSQwLbYi474Us",
  authDomain: "cloudgreenconnect.firebaseapp.com",
  projectId: "cloudgreenconnect",
  storageBucket: "cloudgreenconnect.firebasestorage.app",
  messagingSenderId: "638386564394",
  appId: "1:638386564394:web:adfe2613cd0c8812a9c253",
  measurementId: "G-TXRX2E658X"
};

console.log('⚙️ [firebase-messaging-sw.js] Initializing Firebase...');

// Khởi tạo Firebase
const app = firebase.initializeApp(firebaseConfig);

// Khởi tạo Messaging
const messaging = firebase.messaging();

console.log('✅ [firebase-messaging-sw.js] Firebase Messaging initialized successfully');

// Xử lý sự kiện nhận thông báo khi web đang chạy ngầm (Background)
messaging.onBackgroundMessage(function(payload) {
  console.log('');
  console.log('📬 ═══════════════════════════════════════════════════════════');
  console.log('[firebase-messaging-sw.js] 📬 Received background message!');
  console.log('📬 Origin:', self.location.origin);
  console.log('📬 Payload:', JSON.stringify(payload));
  console.log('📬 ═══════════════════════════════════════════════════════════');
  console.log('');

  // 🚌 GỬI MESSAGE VỀ TẤT CẢ CÁC TAB ĐỂ TRIGGER RELOAD UI
  self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function(clientList) {
    console.log('📢 [firebase-messaging-sw.js] Broadcasting to', clientList.length, 'clients');
    clientList.forEach(function(client) {
      client.postMessage({
        type: 'FCM_BACKGROUND_MESSAGE',
        payload: payload
      });
    });
  });

  // Lấy thông tin từ gói tin gửi về
  const notificationTitle = payload.notification?.title || 'GreenConnect Notification';
  const notificationOptions = {
    body: payload.notification?.body || '',
    // Icon mặc định của Flutter Web
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    // 🔥 THÊM TAG ĐỂ PHÂN BIỆT NOTIFICATION GIỮA CÁC PORT
    tag: `fcm-${self.location.origin}-${Date.now()}`,
    data: payload.data // Truyền data để xử lý khi click
  };

  console.log('🔔 [firebase-messaging-sw.js] Showing notification:', notificationTitle);
  console.log('🔔 [firebase-messaging-sw.js] Tag:', notificationOptions.tag);

  return self.registration.showNotification(notificationTitle, notificationOptions);
});

// Xử lý khi user click vào notification
self.addEventListener('notificationclick', function(event) {
  console.log('👆 [firebase-messaging-sw.js] Notification clicked:', event.notification);
  
  event.notification.close();
  
  // Mở hoặc focus vào tab hiện có
  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function(clientList) {
      // Nếu đã có tab mở, focus vào tab đó
      for (let i = 0; i < clientList.length; i++) {
        const client = clientList[i];
        if (client.url.includes(self.location.origin) && 'focus' in client) {
          return client.focus();
        }
      }
      // Nếu chưa có tab nào, mở tab mới
      if (clients.openWindow) {
        return clients.openWindow('/');
      }
    })
  );
});

console.log('✅ [firebase-messaging-sw.js] All event listeners registered');

// --- Kết thúc file ---