import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class FormRegister extends StatelessWidget {
  // Nhận tất cả state và callback từ widget cha
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordAgainController;
  final bool isLoading;
  final bool isPassword1Obscured;
  final bool isPassword2Obscured;
  final VoidCallback onSubmit;
  final VoidCallback onToggleObscure1;
  final VoidCallback onToggleObscure2;
  final VoidCallback onToggle;
  final VoidCallback?
  onRegisterWithGoogle; // ✅ MOBILE: Tùy chọn, web không dùng
  final String? errorMessage; // ✅ Hiển thị lỗi từ API
  final VoidCallback? onErrorDismiss; // ✅ Clear error khi user type

  const FormRegister({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.passwordAgainController,
    required this.isLoading,
    required this.isPassword1Obscured,
    required this.isPassword2Obscured,
    required this.onSubmit,
    required this.onToggle,
    required this.onToggleObscure1,
    required this.onToggleObscure2,
    this.onRegisterWithGoogle, // ✅ MOBILE: Tùy chọn
    this.errorMessage, // ✅ Lỗi từ API
    this.onErrorDismiss, // ✅ Clear error callback
  });

  // Helper để tạo style cho input (không đổi)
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
      key: formKey, // Sử dụng key từ cha
      autovalidateMode: AutovalidateMode.disabled, // ✅ Chỉ validate khi bấm nút
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: emailController, // Sử dụng controller từ cha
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
            controller: passwordController, // Sử dụng controller từ cha
            obscureText: isPassword1Obscured, // Sử dụng biến từ cha
            onChanged: (_) =>
                onErrorDismiss?.call(), // ✅ Clear error khi user type
            decoration: _buildInputDecoration(
              context,
              'Mật khẩu',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  isPassword1Obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: onToggleObscure1, // Gọi callback từ cha
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
              if (v.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
              final hasUpperCase = v.contains(RegExp(r'[A-Z]'));
              final hasLowerCase = v.contains(RegExp(r'[a-z]'));
              final hasDigit = v.contains(RegExp(r'[0-9]'));
              if (!hasUpperCase || !hasLowerCase || !hasDigit) {
                return 'Mật khẩu phải có chữ hoa, chữ thường và số';
              }
              return null;
            },
          ),
          // ✅ Hiển thị thông báo lỗi màu đỏ DƯỚI Ô MẬT KHẨU ĐẦU TIÊN
          if (errorMessage != null && errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          const SizedBox(height: 12),
          TextFormField(
            controller: passwordAgainController, // Sử dụng controller từ cha
            obscureText: isPassword2Obscured, // Sử dụng biến từ cha
            textInputAction: TextInputAction.done, // ✅ Hiển thị nút Done/Enter
            onFieldSubmitted: (_) {
              // ✅ Nhấn Enter = Đăng ký (nếu không đang loading)
              if (!isLoading) onSubmit();
            },
            onChanged: (_) =>
                onErrorDismiss?.call(), // ✅ Clear error khi user type
            decoration: _buildInputDecoration(
              context,
              'Nhập lại mật khẩu',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  isPassword2Obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: onToggleObscure2, // Gọi callback từ cha
              ),
            ),
            validator: (v) =>
                v == null || v.isEmpty ? 'Vui lòng nhập lại mật khẩu' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isLoading
                ? null
                : onSubmit, // Sử dụng biến/callback từ cha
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
                    'Đăng ký',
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
                text: 'Đã có tài khoản? ',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
                children: [
                  TextSpan(
                    text: 'Đăng nhập',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = onToggle, // Sử dụng callback từ cha
                  ),
                ],
              ),
            ),
          ),
          // ✅ MOBILE: Google register button (chỉ hiển thị nếu callback có)
          if (onRegisterWithGoogle != null) ...[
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
                  onPressed: onRegisterWithGoogle,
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
