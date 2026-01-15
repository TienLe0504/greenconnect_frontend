// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/features/0_auth/MobilePlatform/login_mobile.dart';
// import 'package:green_connect/features/0_auth/MobilePlatform/register_mobile.dart';
// import 'package:green_connect/features/0_auth/MobilePlatform/recovery_mobile.dart';
// import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
// import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';

// enum AuthView { login, register, recovery }

// class ScreenAuth extends StatefulWidget {
//   const ScreenAuth({super.key});

//   @override
//   State<ScreenAuth> createState() => _ScreenAuthState();
// }

// class _ScreenAuthState extends State<ScreenAuth> {
//   // --- STATE TỔNG ---
//   AuthView _currentView = AuthView.login;
//   bool _isLoading = false;

//   // --- State Login ---
//   late GlobalKey<FormState> _loginFormKey;
//   late TextEditingController _loginEmailController;
//   late TextEditingController _loginPasswordController;
//   bool _obscureLoginPassword = true;

//   // --- State Register ---
//   late GlobalKey<FormState> _registerFormKey;
//   late TextEditingController _registerEmailController;
//   late TextEditingController _registerPasswordController;
//   late TextEditingController _registerPasswordAgainController;
//   bool _obscureRegisterPassword1 = true;
//   bool _obscureRegisterPassword2 = true;

//   // --- State Recovery ---
//   late GlobalKey<FormState> _recoveryFormKeyStep1;
//   late GlobalKey<FormState> _recoveryFormKeyStep2;
//   late TextEditingController _recoveryEmailController;
//   late TextEditingController _recoveryCodeController;
//   late TextEditingController _recoveryPasswordController;
//   late TextEditingController _recoveryPasswordAgainController;
//   int _recoveryStep = 1;
//   bool _isCodeInputEnabled = false;
//   bool _obscureRecoveryPassword1 = true;
//   bool _obscureRecoveryPassword2 = true;

//   @override
//   void initState() {
//     super.initState();
//     _loginFormKey = GlobalKey<FormState>();
//     _loginEmailController = TextEditingController();
//     _loginPasswordController = TextEditingController();

//     _registerFormKey = GlobalKey<FormState>();
//     _registerEmailController = TextEditingController();
//     _registerPasswordController = TextEditingController();
//     _registerPasswordAgainController = TextEditingController();

//     _recoveryFormKeyStep1 = GlobalKey<FormState>();
//     _recoveryFormKeyStep2 = GlobalKey<FormState>();
//     _recoveryEmailController = TextEditingController();
//     _recoveryCodeController = TextEditingController();
//     _recoveryPasswordController = TextEditingController();
//     _recoveryPasswordAgainController = TextEditingController();
//   }

//   @override
//   void dispose() {
//     _loginEmailController.dispose();
//     _loginPasswordController.dispose();
//     _registerEmailController.dispose();
//     _registerPasswordController.dispose();
//     _registerPasswordAgainController.dispose();
//     _recoveryEmailController.dispose();
//     _recoveryCodeController.dispose();
//     _recoveryPasswordController.dispose();
//     _recoveryPasswordAgainController.dispose();
//     super.dispose();
//   }

//   void _navigateTo(AuthView view) {
//     setState(() {
//       _currentView = view;
//       _isLoading = false;
//       if (view == AuthView.recovery) {
//         _recoveryStep = 1;
//         _isCodeInputEnabled = false;
//       }
//     });
//   }

//   Future<void> _submitLogin() async {
//     if (!_loginFormKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);
//     await Future.delayed(const Duration(seconds: 2));
//     if (mounted) setState(() => _isLoading = false);
//   }

//   Future<void> _submitRegister() async {
//     if (!_registerFormKey.currentState!.validate()) return;
//     if (_registerPasswordController.text !=
//         _registerPasswordAgainController.text) {
//       if (mounted)
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('Mật khẩu không khớp!')));
//       return;
//     }
//     setState(() => _isLoading = true);
//     await Future.delayed(const Duration(seconds: 2));
//     if (mounted) setState(() => _isLoading = false);
//   }

//   // --- Các hàm Recovery (Giữ nguyên logic của bạn) ---
//   Future<void> _submitVerifyEmail() async {
//     /* Logic cũ */
//   }
//   Future<void> _submitContinueToStep2() async {
//     /* Logic cũ */
//   }
//   Future<void> _submitUpdatePassword() async {
//     /* Logic cũ */
//   }

//   // --- XỬ LÝ GOOGLE SIGN IN ---
//   Future<void> _handleGoogleAuth() async {
//     if (!mounted) return;
//     setState(() => _isLoading = true);
//     try {
//       final authCubit = context.read<AuthCubit>();

//       if (_currentView == AuthView.login) {
//         await authCubit.customerLoginWithGoogle();
//       } else if (_currentView == AuthView.register) {
//         await authCubit.customerRegisterWithGoogle();
//       }
//     } catch (e) {
//       // Bỏ qua lỗi context nếu widget đã unmounted
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               minHeight:
//                   MediaQuery.of(context).size.height -
//                   MediaQuery.of(context).padding.top,
//             ),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 24.0,
//                 vertical: 20.0,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   const GreenConnectLogo(),
//                   const SizedBox(height: 16),
//                   if (_currentView != AuthView.recovery) ...[
//                     const Text(
//                       'Chào mừng bạn',
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF27215B),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Đăng nhập hoặc đăng ký để tiếp tục',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey.shade600,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ] else ...[
//                     const Text(
//                       'Khôi phục mật khẩu',
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF27215B),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 8),
//                   ],
//                   const SizedBox(height: 24),

//                   _buildCurrentAuthView(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCurrentAuthView() {
//     switch (_currentView) {
//       case AuthView.login:
//         return LoginMobile(
//           key: const ValueKey('login'),
//           onToggle: () => _navigateTo(AuthView.register),
//           onForgotPassword: () => _navigateTo(AuthView.recovery),
//           formKey: _loginFormKey,
//           emailController: _loginEmailController,
//           passwordController: _loginPasswordController,
//           isLoading: _isLoading,
//           isPasswordObscured: _obscureLoginPassword,
//           onSubmit: _submitLogin,
//           onToggleObscure: () =>
//               setState(() => _obscureLoginPassword = !_obscureLoginPassword),
//           // ✅ TRUYỀN HÀM GOOGLE
//           onGoogleSignIn: _handleGoogleAuth,
//         );
//       case AuthView.register:
//         return RegisterMobile(
//           key: const ValueKey('register'),
//           onToggle: () => _navigateTo(AuthView.login),
//           formKey: _registerFormKey,
//           emailController: _registerEmailController,
//           passwordController: _registerPasswordController,
//           passwordAgainController: _registerPasswordAgainController,
//           isLoading: _isLoading,
//           isPassword1Obscured: _obscureRegisterPassword1,
//           isPassword2Obscured: _obscureRegisterPassword2,
//           onSubmit: _submitRegister,
//           onToggleObscure1: () => setState(
//             () => _obscureRegisterPassword1 = !_obscureRegisterPassword1,
//           ),
//           onToggleObscure2: () => setState(
//             () => _obscureRegisterPassword2 = !_obscureRegisterPassword2,
//           ),
//           // ✅ TRUYỀN HÀM GOOGLE
//           onGoogleSignIn: _handleGoogleAuth,
//         );
//       case AuthView.recovery:
//         return RecoveryMobile(
//           key: const ValueKey('recovery'),
//           currentStep: _recoveryStep,
//           isLoading: _isLoading,
//           onBackToLogin: () => _navigateTo(AuthView.login),
//           formKeyStep1: _recoveryFormKeyStep1,
//           emailController: _recoveryEmailController,
//           codeController: _recoveryCodeController,
//           isCodeInputEnabled: _isCodeInputEnabled,
//           onVerifyEmail: _submitVerifyEmail,
//           onContinue: _submitContinueToStep2,
//           formKeyStep2: _recoveryFormKeyStep2,
//           passwordController: _recoveryPasswordController,
//           passwordAgainController: _recoveryPasswordAgainController,
//           isPassword1Obscured: _obscureRecoveryPassword1,
//           isPassword2Obscured: _obscureRecoveryPassword2,
//           onToggleObscure1: () => setState(
//             () => _obscureRecoveryPassword1 = !_obscureRecoveryPassword1,
//           ),
//           onToggleObscure2: () => setState(
//             () => _obscureRecoveryPassword2 = !_obscureRecoveryPassword2,
//           ),
//           onUpdatePassword: _submitUpdatePassword,
//         );
//     }
//   }
// }
