import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service xử lý Firebase Authentication & Google Sign In
class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Google OAuth Client ID for Web (từ Firebase cloudgreenconnect)
  static const String _webClientId =
      '638386564394-5uo307f1gba9ap202d26aqa8t493cou9.apps.googleusercontent.com';

  late final GoogleSignIn _googleSignIn;

  FirebaseAuthService() {
    // Initialize GoogleSignIn with clientId for Web only
    _googleSignIn = GoogleSignIn(
      clientId: _webClientId,
      scopes: ['email', 'profile'],
    );
  }

  /// Đăng nhập bằng Google
  /// Trả về User credentials với providerId, email, displayName, photoURL
  Future<UserCredential?> signInWithGoogle() async {
    try {
      print('[FirebaseAuth] Starting Google Sign In...');

      // ✅ Sign out trước để xóa cache và luôn cho phép chọn tài khoản mới
      await _googleSignIn.signOut();
      print('[FirebaseAuth] Cleared previous Google session');

      // 1. Trigger Google Sign In flow (luôn hiển thị dialog chọn tài khoản)
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('[FirebaseAuth] User cancelled Google Sign In');
        return null; // User cancelled
      }

      return await _signInWithGoogleUser(googleUser);
    } catch (e) {
      print('[FirebaseAuth] ERROR: $e');
      rethrow;
    }
  }

  /// Helper method để đăng nhập với Google user
  Future<UserCredential> _signInWithGoogleUser(
    GoogleSignInAccount googleUser,
  ) async {
    print('[FirebaseAuth] Google user: ${googleUser.email}');

    // 2. Obtain auth details
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    print('[FirebaseAuth] Got Google auth tokens');

    // 3. Create Firebase credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    print('[FirebaseAuth] Created Firebase credential');

    // 4. Sign in to Firebase với credential
    final UserCredential userCredential = await _firebaseAuth
        .signInWithCredential(credential);

    print(
      '[FirebaseAuth] Firebase sign in success: ${userCredential.user?.email}',
    );

    return userCredential;
  }

  /// Đăng xuất khỏi Google và Firebase
  Future<void> signOut() async {
    try {
      await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
      print('[FirebaseAuth] Signed out successfully');
    } catch (e) {
      print('[FirebaseAuth] ERROR signing out: $e');
      rethrow;
    }
  }

  /// Lấy Firebase User hiện tại
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Lấy providerId từ Firebase User
  /// Ví dụ: google.com, facebook.com, password
  String? getProviderId() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    // Lấy provider đầu tiên (thường là Google)
    if (user.providerData.isNotEmpty) {
      return user.providerData.first.uid; // UID của provider (Google User ID)
    }

    return user.uid; // Fallback to Firebase UID
  }
}
