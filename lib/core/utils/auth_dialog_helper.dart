import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/features/0_auth/screens/layout/popup_auth.dart';

/// Helper class để hiển thị popup đăng nhập
class AuthDialogHelper {
  /// Hiển thị popup đăng nhập/đăng ký
  ///
  /// Sử dụng khi user chưa đăng nhập và cần authenticate
  static void showAuthDialog(BuildContext context) {
    final authCubit = context.read<AuthCubit>();

    showDialog(
      context: context,
      builder: (ctx) =>
          BlocProvider.value(value: authCubit, child: const PopupAuth()),
    );
  }
}
