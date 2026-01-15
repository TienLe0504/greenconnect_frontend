import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/system_config/system_config_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/system_config/system_config_state.dart';

/// Tab cấu hình AI Prompt cho trợ lý ảo
class AiPromptSettingsTab extends StatefulWidget {
  const AiPromptSettingsTab({Key? key}) : super(key: key);

  @override
  State<AiPromptSettingsTab> createState() => _AiPromptSettingsTabState();
}

class _AiPromptSettingsTabState extends State<AiPromptSettingsTab> {
  final TextEditingController _promptController = TextEditingController();
  bool _isFirstLoad = true; // Track xem có phải lần đầu load không

  @override
  void initState() {
    super.initState();
    // ✅ Delay để context sẵn sàng rồi mới load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPromptData();
    });
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  /// Load AI Prompt data với SWR pattern
  void _loadPromptData() {
    context.read<SystemConfigCubit>().loadChatbotPrompt();
  }

  /// Save AI Prompt
  void _onSavePrompt() {
    final value = _promptController.text.trim();
    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nội dung prompt không được để trống'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<SystemConfigCubit>().updateChatbotPrompt(value);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SystemConfigCubit, SystemConfigState>(
      listener: (context, state) {
        if (state is SystemConfigLoaded) {
          // ✅ SWR Pattern: Update UI với data (cache hoặc API)
          setState(() {
            _promptController.text = state.config.configValue;
            if (_isFirstLoad && !state.isFromCache) {
              _isFirstLoad = false; // Đã load xong lần đầu từ API
            }
          });
        } else if (state is SystemConfigUpdateSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã lưu cấu hình thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is SystemConfigUpdateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is SystemConfigError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi tải cấu hình: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        // ✅ SWR Pattern: Show skeleton ONLY khi:
        // 1. Lần đầu load (isFirstLoad = true)
        // 2. Chưa có cache (state is SystemConfigLoading)
        // 3. Hoặc đang load và chưa có data
        final shouldShowSkeleton =
            _isFirstLoad &&
            (state is SystemConfigLoading ||
                (state is SystemConfigLoaded &&
                    state.isFromCache &&
                    _promptController.text.isEmpty));

        if (shouldShowSkeleton) {
          return _buildSkeletonLoading();
        }

        // Show loading overlay khi update
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'Cấu hình Prompt Trợ lý ảo',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tùy chỉnh prompt hệ thống cho trợ lý ảo AI',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save button giống Footer (đặt ở đầu)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _onSavePrompt,
                      icon: const Icon(Icons.save, size: 16),
                      label: Text(
                        'Lưu tất cả thay đổi',
                        style: GoogleFonts.montserrat(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  // Card chứa textarea
                  _buildCard(
                    title: 'System Prompt',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nhập prompt hệ thống để định hướng cách trợ lý ảo trả lời:',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Textarea lớn
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller: _promptController,
                            maxLines: 20,
                            decoration: InputDecoration(
                              hintText:
                                  'Ví dụ: Bạn là trợ lý ảo của GreenConnect, chuyên tư vấn về các sản phẩm xanh, hữu cơ và thân thiện với môi trường...',
                              hintStyle: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.grey.shade400,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(16),
                            ),
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: AdminColors.textPrimary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Loading overlay khi update
            if (state is SystemConfigUpdateLoading)
              Container(
                color: Colors.black26,
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }

  /// Helper: Build card wrapper
  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  /// Skeleton loading (giống Footer)
  Widget _buildSkeletonLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Container(
            width: 280,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 220,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 24),

          // Save button skeleton
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            alignment: Alignment.centerRight,
            child: Container(
              width: 180,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // Card skeleton
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title skeleton
                Container(
                  width: 150,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                // Description skeleton
                Container(
                  width: double.infinity,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                // Textarea skeleton
                Container(
                  width: double.infinity,
                  height: 400,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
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
