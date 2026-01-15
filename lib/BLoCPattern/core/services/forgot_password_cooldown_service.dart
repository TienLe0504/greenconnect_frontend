/// 🔐 Forgot Password Cooldown Service
/// Quản lý rate limiting cho chức năng quên mật khẩu (3 phút cooldown)
/// Sử dụng in-memory storage với singleton pattern để persist trong session
class ForgotPasswordCooldownService {
  static const int _cooldownSeconds = 180; // 3 phút

  /// Singleton pattern
  static final ForgotPasswordCooldownService _instance =
      ForgotPasswordCooldownService._internal();
  factory ForgotPasswordCooldownService() => _instance;
  ForgotPasswordCooldownService._internal();

  /// In-memory storage cho thời gian gửi OTP lần cuối
  DateTime? _lastOtpSentTime;

  /// Lưu thời gian gửi OTP lần cuối
  void saveLastOtpSentTime() {
    _lastOtpSentTime = DateTime.now();
    print('💾 [CooldownService] Saved last OTP sent time: $_lastOtpSentTime');
  }

  /// Lấy thời gian gửi OTP lần cuối
  DateTime? getLastOtpSentTime() {
    print('📖 [CooldownService] Last OTP sent time: $_lastOtpSentTime');
    return _lastOtpSentTime;
  }

  /// Kiểm tra xem có thể gửi OTP không
  bool canSendOtp() {
    final lastSentTime = getLastOtpSentTime();
    if (lastSentTime == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastSentTime).inSeconds;
    final canSend = difference >= _cooldownSeconds;

    print(
      '⏱️ [CooldownService] Can send OTP: $canSend (elapsed: $difference seconds)',
    );
    return canSend;
  }

  /// Tính toán số giây còn lại của cooldown
  int getRemainingCooldownSeconds() {
    final lastSentTime = getLastOtpSentTime();
    if (lastSentTime == null) return 0;

    final now = DateTime.now();
    final difference = now.difference(lastSentTime).inSeconds;
    final remaining = _cooldownSeconds - difference;

    return remaining > 0 ? remaining : 0;
  }

  /// Xóa thời gian gửi OTP (dùng khi reset/debug)
  void clearLastOtpSentTime() {
    _lastOtpSentTime = null;
    print('🗑️ [CooldownService] Cleared last OTP sent time');
  }

  /// Format cooldown time (MM:SS)
  String formatCooldownTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
