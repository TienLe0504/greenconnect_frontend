import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../BLoCPattern/blocs/chat/chat_cubit.dart';
import '../BLoCPattern/blocs/chat/chat_state.dart';
import '../BLoCPattern/core/models/chat/chat_message_model.dart';

/// 🔍 WebSocket Debug Panel
///
/// Widget để debug WebSocket connection và message flow
/// Hiển thị:
/// - Trạng thái kết nối WebSocket
/// - Số lượng tin nhắn đã gửi/nhận
/// - Tin nhắn pending
/// - Tin nhắn failed
class WebSocketDebugPanel extends StatelessWidget {
  const WebSocketDebugPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        if (state is! ChatLoaded) {
          return const SizedBox.shrink();
        }

        final isConnected = state.isConnected;
        final messages = state.conversation.messages;
        final pendingCount = messages.where((m) => m.isPending).length;
        final failedCount = messages.where((m) => m.isFailed).length;
        final sentCount = messages.where((m) => m.isSent).length;

        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isConnected ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.bug_report, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'WebSocket Debug',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white38),

              // Connection Status
              _buildRow(
                '🔌 Connection',
                isConnected ? 'CONNECTED ✅' : 'DISCONNECTED ❌',
                isConnected ? Colors.green : Colors.red,
              ),

              // Message Stats
              _buildRow('📤 Sent', sentCount.toString(), Colors.green),
              _buildRow('⏳ Pending', pendingCount.toString(), Colors.orange),
              _buildRow('❌ Failed', failedCount.toString(), Colors.red),
              _buildRow('📊 Total', messages.length.toString(), Colors.blue),

              // Last Message
              if (messages.isNotEmpty) ...[
                const Divider(color: Colors.white38),
                const Text(
                  'Last Message:',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '${messages.last.senderName}: ${messages.last.content}',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Status: ${messages.last.status.name.toUpperCase()}',
                  style: TextStyle(
                    color: _getStatusColor(messages.last.status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(MessageStatus status) {
    switch (status) {
      case MessageStatus.sent:
        return Colors.green;
      case MessageStatus.pending:
        return Colors.orange;
      case MessageStatus.failed:
        return Colors.red;
    }
  }
}

/// 🔍 WebSocket Log Viewer
///
/// Widget để xem log realtime của WebSocket
class WebSocketLogViewer extends StatefulWidget {
  const WebSocketLogViewer({super.key});

  @override
  State<WebSocketLogViewer> createState() => _WebSocketLogViewerState();
}

class _WebSocketLogViewerState extends State<WebSocketLogViewer> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    // Log sẽ được thêm từ các print statements trong ChatCubit
    _logs.add('${DateTime.now()}: 🔍 WebSocket Log Viewer started');
  }

  void addLog(String log) {
    if (!mounted) return;
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)}: $log');
      if (_logs.length > 100) {
        _logs.removeAt(0); // Giữ tối đa 100 logs
      }
    });

    // Auto scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📋 WebSocket Logs',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.white, size: 16),
                onPressed: () {
                  setState(() {
                    _logs.clear();
                  });
                },
              ),
            ],
          ),
          const Divider(color: Colors.white38),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                return Text(
                  log,
                  style: TextStyle(
                    color: _getLogColor(log),
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getLogColor(String log) {
    if (log.contains('✅') || log.contains('CONNECTED')) return Colors.green;
    if (log.contains('❌') || log.contains('FAILED')) return Colors.red;
    if (log.contains('📨') || log.contains('RECEIVED')) return Colors.blue;
    if (log.contains('📤') || log.contains('SENDING')) return Colors.orange;
    if (log.contains('⏳') || log.contains('PENDING')) return Colors.yellow;
    return Colors.white70;
  }
}
