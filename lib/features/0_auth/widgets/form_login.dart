import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class FormLogin extends StatelessWidget {
  // --- THAM SỐ NHẬN TỪ WIDGET CHA ---

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final bool isPasswordObscured;
  final VoidCallback onSubmit;
  final VoidCallback onToggleObscure;
  final VoidCallback onToggle; // Chuyển sang form đăng ký
  final VoidCallback onForgotPassword; // <-- BỔ SUNG THAM SỐ CÒN THIẾU
  final VoidCallback?
  onLoginWithGoogle; // ✅ MOBILE: Đăng nhập Google (tùy chọn)
  final String? errorMessage; // ✅ Hiển thị lỗi từ API
  final VoidCallback? onErrorDismiss; // ✅ Clear error khi user type

  const FormLogin({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.isPasswordObscured,
    required this.onSubmit,
    required this.onToggleObscure,
    required this.onToggle,
    required this.onForgotPassword, // <-- BỔ SUNG THAM SỐ CÒN THIẾU
    this.onLoginWithGoogle, // ✅ MOBILE: Tham số tùy chọn
    this.errorMessage, // ✅ Lỗi từ API
    this.onErrorDismiss, // ✅ Clear error callback
  });

  // Helper để tạo style chung cho các ô input
  InputDecoration _buildInputDecoration(
    BuildContext context,
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey.shade600, size: 20),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.disabled, // ✅ Chỉ validate khi bấm nút
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) =>
                onErrorDismiss?.call(), // ✅ Clear error khi user type
            decoration: _buildInputDecoration(
              context,
              'Email',
              Icons.email_outlined,
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Email không hợp lệ' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: passwordController,
            obscureText: isPasswordObscured,
            textInputAction: TextInputAction.done, // ✅ Hiển thị nút Done/Enter
            onFieldSubmitted: (_) {
              // ✅ Nhấn Enter = Submit form (nếu không đang loading)
              if (!isLoading) onSubmit();
            },
            onChanged: (_) =>
                onErrorDismiss?.call(), // ✅ Clear error khi user type
            decoration: _buildInputDecoration(
              context,
              'Mật khẩu',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  isPasswordObscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: onToggleObscure,
              ),
            ),
            validator: (v) => v == null || v.length < 8
                ? 'Mật khẩu phải có ít nhất 8 ký tự'
                : null,
          ),
          // ✅ Hiển thị thông báo lỗi màu đỏ DƯỚI ô mật khẩu
          if (errorMessage != null && errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          const SizedBox(height: 8),

          // --- NÚT "QUÊN MẬT KHẨU" ---
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onForgotPassword, // Gọi hàm xử lý từ cha
              child: const Text('Quên mật khẩu?'),
            ),
          ),
          const SizedBox(height: 8),

          // --- NÚT ĐĂNG NHẬP ---
          ElevatedButton(
            onPressed: isLoading ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 53, 86, 234),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Đăng nhập',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.center,
            child: Text.rich(
              TextSpan(
                text: 'Chưa có tài khoản? ',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
                children: [
                  TextSpan(
                    text: 'Đăng ký ngay',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()..onTap = onToggle,
                  ),
                ],
              ),
            ),
          ),
          // ✅ MOBILE: Divider và nút Google (chỉ hiển thị khi có callback)
          if (onLoginWithGoogle != null) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey[300])),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Hoặc',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey[300])),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.center,
              child: CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF4285F4), // ✅ Google Blue
                child: IconButton(
                  onPressed: onLoginWithGoogle,
                  icon: const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  iconSize: 24,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
