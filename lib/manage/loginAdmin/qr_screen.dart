import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// 📱 QR Code Screen - Hiển thị QR để quét bằng Google Authenticator
///
/// User chưa kích hoạt 2FA → hiển thị QR code
/// Sau khi quét xong → chuyển sang màn hình nhập OTP
class QRCodeScreen extends StatelessWidget {
  final LoginInitialResponse loginInitialResponse;

  const QRCodeScreen({Key? key, required this.loginInitialResponse})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 500,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AdminColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AdminColors.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildQRCode(),
                const SizedBox(height: 32),
                _buildInstructions(),
                // const SizedBox(height: 24),
                // _buildSecretKey(context),
                const SizedBox(height: 32),
                _buildNextButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AdminColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.qr_code_2,
            size: 44,
            color: AdminColors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Kích hoạt Google Authenticator',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Quét mã QR bằng ứng dụng Google Authenticator',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQRCode() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AdminColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border, width: 2),
        ),
        child: QrImageView(
          data: loginInitialResponse.qrCodeUrl ?? '',
          version: QrVersions.auto,
          size: 220,
          backgroundColor: AdminColors.white,
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hướng dẫn:',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildInstructionItem(
            '1',
            'Mở ứng dụng Google Authenticator trên điện thoại',
          ),
          _buildInstructionItem('2', 'Nhấn nút "+" để thêm tài khoản mới'),
          _buildInstructionItem('3', 'Chọn "Quét mã QR" và quét mã bên trên'),
          _buildInstructionItem(
            '4',
            'Nhập mã 6 số từ ứng dụng để hoàn tất kích hoạt',
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AdminColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AdminColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecretKey(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hoặc nhập mã thủ công:',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  loginInitialResponse.secretKey ?? 'N/A',
                  style: GoogleFonts.robotoMono(
                    fontSize: 14,
                    color: AdminColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                color: AdminColors.primary,
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: loginInitialResponse.secretKey ?? ''),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã sao chép mã vào clipboard',
                        style: GoogleFonts.montserrat(),
                      ),
                      backgroundColor: AdminColors.success,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                tooltip: 'Sao chép',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // Chuyển sang màn hình nhập OTP
        context.go('/manage/otp', extra: loginInitialResponse);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AdminColors.primary,
        foregroundColor: AdminColors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(
        'Tiếp theo',
        style: GoogleFonts.montserrat(
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
