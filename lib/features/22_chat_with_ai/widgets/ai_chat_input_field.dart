import 'package:flutter/material.dart';

typedef OnSendAiMessage = void Function(String content);

class AiChatInputField extends StatefulWidget {
  final OnSendAiMessage onSendMessage;
  final bool isSending; // ✅ Đang chờ AI phản hồi

  const AiChatInputField({
    Key? key,
    required this.onSendMessage,
    this.isSending = false,
  }) : super(key: key);

  @override
  State<AiChatInputField> createState() => _AiChatInputFieldState();
}

class _AiChatInputFieldState extends State<AiChatInputField> {
  late TextEditingController _textController;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _textController.text.trim().isNotEmpty;
    });
  }

  void _sendMessage() {
    // ✅ Không gửi nếu đang chờ AI hoặc không có text
    if (!_hasText || widget.isSending) return;

    final text = _textController.text.trim();
    widget.onSendMessage(text);
    _textController.clear();
    setState(() => _hasText = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Text input
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  // ✅ Đổi màu nền nhẹ khi đang khóa để báo hiệu người dùng
                  color: widget.isSending ? Colors.grey[200] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: widget.isSending
                        ? Colors.grey[400]!
                        : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  maxLines: null,
                  maxLength: 2000, // ✅ Giới hạn 2000 ký tự (hợp lý cho AI chat)
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  enabled: !widget.isSending, // ✅ Disable khi đang chờ AI
                  decoration: InputDecoration(
                    hintText: widget.isSending
                        ? 'Đang chờ AI phản hồi...' // ✅ Thông báo trạng thái
                        : 'Nhập tin nhắn...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      // ✅ Đổi màu hint text sang cam khi đang chờ để gây chú ý
                      color: widget.isSending
                          ? Colors.orange[800]
                          : Colors.grey,
                      fontStyle: widget.isSending
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    counterText: "", // ✅ Ẩn bộ đếm số ký tự cho gọn
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Send button
            GestureDetector(
              // ✅ Chặn click khi đang gửi
              onTap: (_hasText && !widget.isSending) ? _sendMessage : null,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isSending
                      ? Colors
                            .orange // ✅ Màu cam báo hiệu trạng thái chờ
                      : (_hasText ? const Color(0xFF0D58A2) : Colors.grey[300]),
                ),
                child: Center(
                  child: widget.isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.send,
                          size: 20,
                          color: _hasText ? Colors.white : Colors.grey[500],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
