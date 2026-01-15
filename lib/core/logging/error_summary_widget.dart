// lib/core/logging/error_summary_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_logger.dart';

/// Widget để hiển thị summary các lỗi (chỉ hiển thị trong debug mode)
class ErrorSummaryWidget extends StatelessWidget {
  const ErrorSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: true,
      backgroundColor: Colors.red,
      onPressed: () {
        _showErrorSummary(context);
      },
      child: const Icon(Icons.bug_report, size: 20),
    );
  }

  void _showErrorSummary(BuildContext context) {
    try {
      final summary = AppLogger.instance.getErrorSummary();
      final textLayoutCount = AppLogger.instance.getErrorCount(
        'TEXT_LAYOUT_ERROR',
      );
      final mouseTrackerCount = AppLogger.instance.getErrorCount(
        'MOUSE_TRACKER_ASSERTION',
      );
      final objectCount = AppLogger.instance.getErrorCount(
        'OBJECT_RENDERING_ASSERTION',
      );
      final listTileCount = AppLogger.instance.getErrorCount(
        'LISTTILE_LEADING_WIDTH_ERROR',
      );
      final boxCount = AppLogger.instance.getErrorCount(
        'BOX_RENDERING_ASSERTION',
      );
      final sliverCount = AppLogger.instance.getErrorCount(
        'SLIVER_ADAPTOR_ASSERTION',
      );
      final nullCount = AppLogger.instance.getErrorCount('NULL_VALUE_ERROR');
      final providerCount = AppLogger.instance.getErrorCount(
        'PROVIDER_NOT_FOUND',
      );

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.bug_report, color: Colors.red),
              const SizedBox(width: 8),
              const Text('Error Summary'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildErrorRow('Text Layout', textLayoutCount),
                _buildErrorRow('Mouse Tracker', mouseTrackerCount),
                _buildErrorRow('Object Rendering', objectCount),
                _buildErrorRow(
                  'ListTile Leading Width',
                  listTileCount,
                  isWarning: true,
                ),
                _buildErrorRow('Box Rendering', boxCount),
                _buildErrorRow('Sliver Adaptor', sliverCount),
                _buildErrorRow('Null Value', nullCount),
                _buildErrorRow(
                  'Provider Not Found',
                  providerCount,
                  isWarning: true,
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Total Errors: ${textLayoutCount + mouseTrackerCount + objectCount + listTileCount + boxCount + sliverCount + nullCount + providerCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  summary,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: summary));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              },
              child: const Text('Copy'),
            ),
            TextButton(
              onPressed: () {
                AppLogger.instance.clearErrorHistory();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Error history cleared')),
                );
              },
              child: const Text('Clear'),
            ),
            TextButton(
              onPressed: () {
                AppLogger.instance.printErrorSummary();
                Navigator.pop(context);
              },
              child: const Text('Print to Console'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logger Not Initialized'),
          content: Text('Please initialize AppLogger first.\n\nError: $e'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildErrorRow(String label, int count, {bool isWarning = false}) {
    final color = count > 0
        ? (isWarning ? Colors.orange : Colors.red)
        : Colors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            count > 0 ? Icons.error : Icons.check_circle,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: count > 0 ? Colors.black : Colors.grey),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
