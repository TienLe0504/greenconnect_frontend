import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/core/widgets/cart_quantity_button.dart';
import '../models/ai_message_model.dart';

class AiMessageBubble extends StatefulWidget {
  final AiChatMessage message;

  const AiMessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  State<AiMessageBubble> createState() => _AiMessageBubbleState();
}

class _AiMessageBubbleState extends State<AiMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisAlignment: widget.message.isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!widget.message.isUser) _buildBotAvatar(),
            if (!widget.message.isUser) const SizedBox(width: 8),
            Flexible(child: _buildBubbleContent()),
            if (widget.message.isUser) const SizedBox(width: 8),
            if (widget.message.isUser) _buildUserAvatar(),
          ],
        ),
      ),
    );
  }

  Widget _buildBotAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Colors.blue[400]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.smart_toy, color: Colors.white, size: 18),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Colors.green[400]!, Colors.green[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 18),
    );
  }

  Widget _buildBubbleContent() {
    // Typing indicator cho bot
    if (!widget.message.isUser &&
        widget.message.content == '...' &&
        widget.message.status == AiMessageStatus.pending) {
      return _buildTypingIndicator();
    }

    return Column(
      crossAxisAlignment: widget.message.isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: widget.message.isUser
                ? const Color(0xFF0D58A2)
                : Colors.grey[200],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: widget.message.isUser
                  ? const Radius.circular(16)
                  : const Radius.circular(4),
              bottomRight: widget.message.isUser
                  ? const Radius.circular(4)
                  : const Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildMessageContent(),
        ),
        const SizedBox(height: 4),
        // Product suggestions (nếu có)
        if (widget.message.suggestedProducts != null &&
            widget.message.suggestedProducts!.isNotEmpty)
          _buildProductSuggestions(),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTime(widget.message.timestamp),
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            if (widget.message.isUser) ...[
              const SizedBox(width: 4),
              _buildStatusIcon(widget.message.status),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildMessageContent() {
    final content = widget.message.content;
    final urlRegex = RegExp(
      r'(https?://[^\s]+\.(jpg|jpeg|png|gif|webp))',
      caseSensitive: false,
    );
    final matches = urlRegex.allMatches(content);

    // Nếu không có link ảnh, hiện text thông thường
    if (matches.isEmpty) {
      return _buildTextContent(content);
    }

    // Có link ảnh -> tách text và ảnh
    List<Widget> contentWidgets = [];
    int lastIndex = 0;

    for (final match in matches) {
      // Text trước ảnh
      if (match.start > lastIndex) {
        final textBefore = content.substring(lastIndex, match.start).trim();
        if (textBefore.isNotEmpty) {
          contentWidgets.add(_buildTextContent(textBefore));
          contentWidgets.add(const SizedBox(height: 8));
        }
      }

      // Ảnh từ URL
      final imageUrl = match.group(0)!;
      contentWidgets.add(_buildCachedImage(imageUrl));
      contentWidgets.add(const SizedBox(height: 8));

      lastIndex = match.end;
    }

    // Text sau ảnh cuối
    if (lastIndex < content.length) {
      final textAfter = content.substring(lastIndex).trim();
      if (textAfter.isNotEmpty) {
        contentWidgets.add(_buildTextContent(textAfter));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: contentWidgets,
    );
  }

  Widget _buildTextContent(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        color: widget.message.isUser ? Colors.white : Colors.black87,
        height: 1.4,
      ),
    );
  }

  Widget _buildCachedImage(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 150,
          color: Colors.grey[300],
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.message.isUser ? Colors.white : Colors.blue,
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          height: 150,
          color: Colors.grey[200],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 40, color: Colors.grey[400]),
              const SizedBox(height: 8),
              Text(
                'Không thể tải ảnh',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductSuggestions() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sản phẩm gợi ý:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          ...widget.message.suggestedProducts!.map((product) {
            return _buildProductCard(product);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildProductCard(AiProductSuggestion product) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: product.mainImage,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 50,
                  height: 50,
                  color: Colors.grey[200],
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[400]!,
                        ),
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 50,
                  height: 50,
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.image_not_supported,
                    size: 30,
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.priceRange,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),
            // ⭐ Nút thêm giỏ hàng với CartQuantityButton (chỉ hiện khi có defaultVariantId)
            if (product.defaultVariantId != null) _buildCartButton(product),
          ],
        ),
      ),
    );
  }

  /// ⭐ Nút thêm giỏ hàng sử dụng CartQuantityButton
  Widget _buildCartButton(AiProductSuggestion product) {
    // Kiểm tra đăng nhập và role
    final authState = context.read<AuthCubit>().state;
    final isCustomer =
        authState is AuthAuthenticated &&
        authState.user.primaryRole == 'CUSTOMER';

    if (!isCustomer) {
      // Không phải customer -> hiện nút disabled
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.add, color: Colors.grey[500], size: 20),
      );
    }

    // Customer -> hiện CartQuantityButton
    return CartQuantityButton(
      variantId: product.defaultVariantId!,
      productId: product.id,
      stockQuantity: 999, // Giả sử còn hàng (server sẽ validate lại)
      size: CartButtonSize.small,
      showHoverText: false,
      isHovered: false,
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTypingDot(0),
          const SizedBox(width: 4),
          _buildTypingDot(200),
          const SizedBox(width: 4),
          _buildTypingDot(400),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int delay) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[400]!.withOpacity(0.4 + (value * 0.6)),
          ),
        );
      },
      onEnd: () {
        if (mounted) {
          Future.delayed(Duration(milliseconds: delay), () {
            if (mounted) setState(() {});
          });
        }
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    final now = DateTime.now();
    final isToday =
        dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;

    if (isToday) {
      return '$hour:$minute';
    } else {
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = dateTime.month.toString().padLeft(2, '0');
      return '$hour:$minute • $day/$month';
    }
  }

  Widget _buildStatusIcon(AiMessageStatus status) {
    switch (status) {
      case AiMessageStatus.pending:
        return Icon(Icons.access_time, size: 12, color: Colors.grey[400]);
      case AiMessageStatus.sent:
        return Icon(Icons.check, size: 12, color: Colors.grey[400]);
      case AiMessageStatus.failed:
        return Icon(Icons.error_outline, size: 12, color: Colors.red[400]);
    }
  }
}
