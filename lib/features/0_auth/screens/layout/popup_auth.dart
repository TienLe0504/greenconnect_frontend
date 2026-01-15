import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:green_connect/features/0_auth/widgets/form_login.dart';
import 'package:green_connect/features/0_auth/widgets/form_register.dart';
import 'package:green_connect/features/0_auth/widgets/form_recovery_password.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_cubit.dart';

// Enum để quản lý các màn hình khác nhau một cách rõ ràng
enum AuthView { login, register, recovery }

class PopupAuth extends StatefulWidget {
  const PopupAuth({super.key});

  @override
  State<PopupAuth> createState() => _PopupAuthState();
}

class _PopupAuthState extends State<PopupAuth> {
  // --- STATE TỔNG ---
  AuthView _currentView = AuthView.login;
  bool _isLoading = false;

  // --- State cho Form Login ---
  late GlobalKey<FormState> _loginFormKey;
  late TextEditingController _loginEmailController;
  late TextEditingController _loginPasswordController;
  bool _obscureLoginPassword = true;
  String? _loginErrorMessage; // ✅ Lỗi hiển thị trên form login

  // --- State cho Form Register ---
  late GlobalKey<FormState> _registerFormKey;
  late TextEditingController _registerEmailController;
  late TextEditingController _registerPasswordController;
  late TextEditingController _registerPasswordAgainController;
  bool _obscureRegisterPassword1 = true;
  bool _obscureRegisterPassword2 = true;
  String? _registerErrorMessage; // ✅ Lỗi hiển thị trên form register

  // --- State cho Form Recovery ---
  late GlobalKey<FormState> _recoveryFormKeyStep1;
  late GlobalKey<FormState> _recoveryFormKeyStep2;
  late GlobalKey<FormRecoveryPasswordState>
  _recoveryFormWidgetKey; // ✅ Key để gọi method của widget
  late TextEditingController _recoveryEmailController;
  late TextEditingController _recoveryCodeController;
  late TextEditingController _recoveryPasswordController;
  late TextEditingController _recoveryPasswordAgainController;
  int _recoveryStep = 1;
  bool _isCodeInputEnabled = false;
  bool _obscureRecoveryPassword1 = true;
  bool _obscureRecoveryPassword2 = true;
  String? _recoveryErrorMessage; // ✅ Lỗi hiển thị trên form recovery

  @override
  void initState() {
    super.initState();
    // Khởi tạo tất cả state
    _loginFormKey = GlobalKey<FormState>();
    _loginEmailController = TextEditingController();
    _loginPasswordController = TextEditingController();

    _registerFormKey = GlobalKey<FormState>();
    _registerEmailController = TextEditingController();
    _registerPasswordController = TextEditingController();
    _registerPasswordAgainController = TextEditingController();

    _recoveryFormKeyStep1 = GlobalKey<FormState>();
    _recoveryFormKeyStep2 = GlobalKey<FormState>();
    _recoveryFormWidgetKey =
        GlobalKey<FormRecoveryPasswordState>(); // ✅ Khởi tạo widget key
    _recoveryEmailController = TextEditingController();
    _recoveryCodeController = TextEditingController();
    _recoveryPasswordController = TextEditingController();
    _recoveryPasswordAgainController = TextEditingController();
  }

  @override
  void dispose() {
    // Huỷ tất cả controller
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerPasswordAgainController.dispose();
    _recoveryEmailController.dispose();
    _recoveryCodeController.dispose();
    _recoveryPasswordController.dispose();
    _recoveryPasswordAgainController.dispose();
    super.dispose();
  }

  // --- CÁC HÀM ĐIỀU HƯỚNG VÀ XỬ LÝ LOGIC ---

  void _navigateTo(AuthView view) {
    setState(() {
      _currentView = view;
      _isLoading = false;
      // ✅ Clear error messages khi chuyển view
      _loginErrorMessage = null;
      _registerErrorMessage = null;
      _recoveryErrorMessage = null;
      if (view == AuthView.recovery) {
        _recoveryStep = 1;
        _isCodeInputEnabled = false;
      }
    });
  }

  Future<void> _submitLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;

    // Gọi customerLogin từ AuthCubit
    // BlocListener sẽ tự động lắng nghe kết quả và cập nhật _isLoading
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerLogin(
      _loginEmailController.text.trim(),
      _loginPasswordController.text,
      'Web - Customer Login',
    );
  }

  Future<void> _submitLoginWithGoogle() async {
    // Gọi customerLoginWithGoogle từ AuthCubit
    // BlocListener sẽ tự động lắng nghe kết quả và cập nhật _isLoading
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerLoginWithGoogle();
  }

  Future<void> _submitRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;
    if (_registerPasswordController.text !=
        _registerPasswordAgainController.text) {
      // ✅ Hiển thị lỗi trên form thay vì ScaffoldMessenger
      setState(() {
        _registerErrorMessage = 'Mật khẩu không khớp!';
      });
      return;
    }

    // ✅ Gọi customerRegister từ AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerRegister(
      _registerEmailController.text.trim(),
      _registerPasswordController.text,
      _registerPasswordAgainController.text,
    );
  }

  Future<void> _submitRegisterWithGoogle() async {
    // ✅ Gọi customerRegisterWithGoogle từ AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerRegisterWithGoogle();
  }

  // --- HÀM QUÊN MẬT KHẨU ---
  Future<void> _submitVerifyEmail() async {
    print('📧 _submitVerifyEmail called!');
    print('📋 Form currentState: ${_recoveryFormKeyStep1.currentState}');
    print('📝 Email value: ${_recoveryEmailController.text}');

    if (_recoveryFormKeyStep1.currentState == null) {
      print('❌ Form currentState is null!');
      return;
    }

    if (!_recoveryFormKeyStep1.currentState!.validate()) {
      print('❌ Validation failed!');
      return;
    }
    print('✅ Validation passed!');

    // ✅ Gọi AuthCubit để gửi OTP
    final authCubit = context.read<AuthCubit>();
    await authCubit.sendOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
    );
  }

  Future<void> _submitContinueToStep2() async {
    print('✅ _submitContinueToStep2 called!');

    if (!_recoveryFormKeyStep1.currentState!.validate()) {
      print('❌ Validation failed!');
      return;
    }

    print('📧 Email: ${_recoveryEmailController.text}');
    print('🔑 OTP: ${_recoveryCodeController.text}');

    // ✅ Gọi AuthCubit để verify OTP trước khi chuyển step
    final authCubit = context.read<AuthCubit>();
    await authCubit.verifyOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
    );

    // Note: Chuyển sang bước 2 sẽ được xử lý trong BlocListener
    // khi nhận được AuthForgotPasswordOtpVerified state
  }

  Future<void> _submitUpdatePassword() async {
    if (!_recoveryFormKeyStep2.currentState!.validate()) return;
    if (_recoveryPasswordController.text !=
        _recoveryPasswordAgainController.text) {
      // ✅ Hiển thị lỗi trên form thay vì ScaffoldMessenger
      setState(() {
        _recoveryErrorMessage = 'Mật khẩu không khớp!';
      });
      return;
    }

    // ✅ Gọi AuthCubit để reset password với OTP
    final authCubit = context.read<AuthCubit>();
    await authCubit.resetPasswordWithOtp(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
      _recoveryPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // ✅ Lắng nghe state changes từ AuthCubit
        if (state is AuthLoading ||
            state is AuthRegisterLoading ||
            state is AuthGoogleAuthLoading ||
            state is AuthForgotPasswordLoading) {
          // Đang xử lý - hiển thị loading
          setState(() => _isLoading = true);
        } else if (state is AuthForgotPasswordOtpSent) {
          // ✅ Gửi OTP thành công - mở khóa ô nhập OTP VÀ start cooldown timer
          print('📧 [PopupAuth] AuthForgotPasswordOtpSent received!');

          setState(() {
            _isLoading = false;
            _isCodeInputEnabled = true;
          });

          print(
            '🔑 [PopupAuth] Widget key currentState: ${_recoveryFormWidgetKey.currentState}',
          );

          // ✅ GỌI method của FormRecoveryPassword để start cooldown CHỈ KHI API THÀNH CÔNG
          if (_recoveryFormWidgetKey.currentState != null) {
            print('✅ [PopupAuth] Gọi startCooldownTimer()...');
            _recoveryFormWidgetKey.currentState?.startCooldownTimer();
          } else {
            print('❌ [PopupAuth] ERROR: currentState is NULL!');
            // Nếu currentState null, đợi 1 frame rồi thử lại
            WidgetsBinding.instance.addPostFrameCallback((_) {
              print('🔄 [PopupAuth] Retry startCooldownTimer() sau 1 frame...');
              _recoveryFormWidgetKey.currentState?.startCooldownTimer();
            });
          }
        } else if (state is AuthForgotPasswordOtpVerified) {
          // ✅ Xác thực OTP thành công - chuyển sang bước 2 (đổi mật khẩu)
          setState(() {
            _isLoading = false;
            _recoveryStep = 2; // Chuyển sang step 2
          });
        } else if (state is AuthForgotPasswordSuccess) {
          // ✅ Reset password thành công - chuyển sang login
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
            _loginEmailController.text = _recoveryEmailController.text;
          });
        } else if (state is AuthForgotPasswordFailure) {
          // ❌ Lỗi forgot password - hiển thị lỗi trên form (KHÔNG dùng ScaffoldMessenger)
          setState(() {
            _isLoading = false;
            _recoveryErrorMessage = state.message; // ✅ Hiển thị lỗi trên form
          });
        } else if (state is AuthAuthenticated) {
          // ✅ Đăng nhập thành công
          setState(() => _isLoading = false);

          // 🔥 GỌI PROFILE CUBIT ĐỂ LẤY THÔNG TIN USER
          final profileCubit = context.read<ProfileCubit>();
          final email = state.user.email;
          print(
            '📞 [PopupAuth] Calling ProfileCubit.getProfileByEmail($email)',
          );
          profileCubit.getProfileByEmail(email);

          // 🔍 GỌI SEARCH HISTORY CUBIT ĐỂ LOAD LỊCH SỬ TÌm KIẾM (CHỈ CHO CUSTOMER)
          // try {
          //   final searchHistoryCubit = context.read<SearchHistoryCubit>();
          //   print('📞 [PopupAuth] Calling SearchHistoryCubit.loadRecentSearches()');
          //   searchHistoryCubit.loadRecentSearches(forceRefresh: true);
          // } catch (e) {
          //   print('⚠️ [PopupAuth] SearchHistoryCubit not available: $e');
          // }

          // Đóng popup
          Navigator.of(context).pop();
        } else if (state is AuthRegisterSuccess) {
          // ✅ Đăng ký thành công - chuyển sang login và auto-fill email
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
            _loginEmailController.text = state.email ?? ''; // Auto-fill email
          });
        } else if (state is AuthGoogleRegisterSuccess) {
          // ✅ Đăng ký Google thành công - chuyển sang login
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
          });
        } else if (state is AuthLoginFailure) {
          // ❌ Đăng nhập thất bại - hiển thị lỗi trên form (KHÔNG dùng ScaffoldMessenger)
          setState(() {
            _isLoading = false;
            _loginErrorMessage = state.message; // ✅ Hiển thị lỗi trên form
          });
        } else if (state is AuthRegisterFailure) {
          // ❌ Đăng ký thất bại - hiển thị lỗi trên form (KHÔNG dùng ScaffoldMessenger)
          setState(() {
            _isLoading = false;
            _registerErrorMessage = state.message; // ✅ Hiển thị lỗi trên form
          });
        } else if (state is AuthGoogleAuthFailure) {
          // ❌ Google auth thất bại - hiển thị lỗi trên form (KHÔNG dùng ScaffoldMessenger)
          setState(() {
            _isLoading = false;
            // Google auth có thể là login hoặc register, hiển thị lỗi tương ứng
            if (_currentView == AuthView.login) {
              _loginErrorMessage = state.message;
            } else {
              _registerErrorMessage = state.message;
            }
          });
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final content = _buildRightPaneContent();
                      if (constraints.maxWidth < 600) {
                        return content;
                      } else {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 4, child: _buildLeftPaneContent()),
                              Expanded(flex: 5, child: content),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.transparent,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                        splashRadius: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightPaneContent() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const GreenConnectLogo(),
              const SizedBox(height: 16),
              if (_currentView != AuthView.recovery) ...[
                const Text(
                  'Chào mừng bạn',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27215B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Đăng nhập hoặc đăng ký để tiếp tục',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                const Text(
                  'Khôi phục mật khẩu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27215B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 24),

              if (_currentView != AuthView.recovery) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            // ✅ Nút Google duy nhất - tự động gọi đúng endpoint
                            if (_currentView == AuthView.login) {
                              print('🔵 [PopupAuth] Nút Google → Gọi LOGIN');
                              _submitLoginWithGoogle();
                            } else if (_currentView == AuthView.register) {
                              print('🟢 [PopupAuth] Nút Google → Gọi REGISTER');
                              _submitRegisterWithGoogle();
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: FaIcon(
                            FontAwesomeIcons.google,
                            size: 20,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          _currentView == AuthView.login
                              ? 'Đăng nhập với Google'
                              : 'Đăng ký với Google',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'HOẶC',
                          style: TextStyle(
                            color: Colors.black45,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),
                ),
              ],
              _buildCurrentAuthView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentAuthView() {
    switch (_currentView) {
      case AuthView.login:
        return FormLogin(
          key: const ValueKey('login'),
          onToggle: () => _navigateTo(AuthView.register),
          onForgotPassword: () => _navigateTo(AuthView.recovery),
          formKey: _loginFormKey,
          emailController: _loginEmailController,
          passwordController: _loginPasswordController,
          isLoading: _isLoading,
          isPasswordObscured: _obscureLoginPassword,
          onSubmit: _submitLogin,
          onToggleObscure: () =>
              setState(() => _obscureLoginPassword = !_obscureLoginPassword),
          errorMessage: _loginErrorMessage, // ✅ Hiển thị lỗi
          onErrorDismiss: () =>
              setState(() => _loginErrorMessage = null), // ✅ Clear lỗi
        );
      case AuthView.register:
        return FormRegister(
          key: const ValueKey('register'),
          onToggle: () => _navigateTo(AuthView.login),
          formKey: _registerFormKey,
          emailController: _registerEmailController,
          passwordController: _registerPasswordController,
          passwordAgainController: _registerPasswordAgainController,
          isLoading: _isLoading,
          isPassword1Obscured: _obscureRegisterPassword1,
          isPassword2Obscured: _obscureRegisterPassword2,
          onSubmit: _submitRegister,
          onToggleObscure1: () => setState(
            () => _obscureRegisterPassword1 = !_obscureRegisterPassword1,
          ),
          onToggleObscure2: () => setState(
            () => _obscureRegisterPassword2 = !_obscureRegisterPassword2,
          ),
          errorMessage: _registerErrorMessage, // ✅ Hiển thị lỗi
          onErrorDismiss: () =>
              setState(() => _registerErrorMessage = null), // ✅ Clear lỗi
        );
      case AuthView.recovery:
        return FormRecoveryPassword(
          key: _recoveryFormWidgetKey, // ✅ Sử dụng GlobalKey thay vì ValueKey
          currentStep: _recoveryStep,
          isLoading: _isLoading,
          onBackToLogin: () => _navigateTo(AuthView.login),
          formKeyStep1: _recoveryFormKeyStep1,
          emailController: _recoveryEmailController,
          codeController: _recoveryCodeController,
          isCodeInputEnabled: _isCodeInputEnabled,
          onVerifyEmail: _submitVerifyEmail,
          onContinue: _submitContinueToStep2,
          formKeyStep2: _recoveryFormKeyStep2,
          passwordController: _recoveryPasswordController,
          passwordAgainController: _recoveryPasswordAgainController,
          isPassword1Obscured: _obscureRecoveryPassword1,
          isPassword2Obscured: _obscureRecoveryPassword2,
          onToggleObscure1: () => setState(
            () => _obscureRecoveryPassword1 = !_obscureRecoveryPassword1,
          ),
          onToggleObscure2: () => setState(
            () => _obscureRecoveryPassword2 = !_obscureRecoveryPassword2,
          ),
          onUpdatePassword: _submitUpdatePassword,
          errorMessage: _recoveryErrorMessage, // ✅ Hiển thị lỗi
          onErrorDismiss: () =>
              setState(() => _recoveryErrorMessage = null), // ✅ Clear lỗi
        );
    }
  }

  Widget _buildLeftPaneContent() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDEEF4),
        image: DecorationImage(
          image: const AssetImage('lib/Image/Bgreen.png'),
          fit: BoxFit.cover,
          onError: (_, __) {},
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 15,
            left: -15,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                color: const Color(0xFFF94C66),
                child: const Text(
                  'ƯU ĐÃI HẤP DẪN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Spacer(),
                _buildPromoItem(
                  Icons.local_shipping,
                  'Miễn phí giao hàng',
                  subtitle: 'Trong bán kính 5km',
                ),
                _buildPromoItem(
                  Icons.storefront,
                  'Siêu thị thực phẩm sạch',
                  subtitle: 'Chất lượng hàng đầu Việt Nam',
                ),
                _buildPromoItem(
                  Icons.check_circle,
                  'Hơn hàng triệu đơn hàng',
                  subtitle: 'Được giao trên toàn quốc',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoItem(IconData icon, String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color.fromARGB(255, 105, 135, 255), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color.fromARGB(255, 48, 211, 89),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color.fromARGB(179, 0, 0, 0),
                      fontSize: 12,
                      shadows: [Shadow(blurRadius: 1)],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
