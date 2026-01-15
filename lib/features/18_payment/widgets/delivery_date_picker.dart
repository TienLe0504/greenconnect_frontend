import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DeliveryDatePicker extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const DeliveryDatePicker({
    Key? key,
    required this.selectedDate,
    required this.onDateSelected,
  }) : super(key: key);

  @override
  State<DeliveryDatePicker> createState() => _DeliveryDatePickerState();
}

class _DeliveryDatePickerState extends State<DeliveryDatePicker> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
  }

  List<DateTime> _getAvailableDates() {
    final List<DateTime> dates = [];
    final now = DateTime.now();

    // Add remaining days of this week (from today until Sunday)
    DateTime current = now;
    while (current.weekday != 7) {
      // 7 = Sunday
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    // Add Sunday
    dates.add(current);

    // Add next week (Monday to Sunday)
    current = current.add(const Duration(days: 1)); // Start from Monday
    for (int i = 0; i < 7; i++) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }

    return dates;
  }

  @override
  Widget build(BuildContext context) {
    final dates = _getAvailableDates();
    final groupedByWeek = <String, List<DateTime>>{};

    for (var date in dates) {
      final weekLabel = _getWeekLabel(date);
      groupedByWeek.putIfAbsent(weekLabel, () => []).add(date);
    }

    final thisWeekDates = groupedByWeek['Tuần này'] ?? [];
    final nextWeekDates = groupedByWeek['Tuần sau'] ?? [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.white,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 480, maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Lựa ngày giao hàng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // This week
                    if (thisWeekDates.isNotEmpty) ...[
                      Text(
                        'Tuần này',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: thisWeekDates.length,
                          itemBuilder: (context, index) {
                            final date = thisWeekDates[index];
                            final isSelected = _isSameDay(date, _selectedDate);
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index < thisWeekDates.length - 1
                                    ? 16
                                    : 0,
                              ),
                              child: _buildDateOption(date, isSelected),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Next week
                    if (nextWeekDates.isNotEmpty) ...[
                      Text(
                        'Tuần sau',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: nextWeekDates.length,
                          itemBuilder: (context, index) {
                            final date = nextWeekDates[index];
                            final isSelected = _isSameDay(date, _selectedDate);
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index < nextWeekDates.length - 1
                                    ? 16
                                    : 0,
                              ),
                              child: _buildDateOption(date, isSelected),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0EA5E9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onPressed: () {
                      widget.onDateSelected(_selectedDate);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Xác nhận',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateOption(DateTime date, bool isSelected) {
    final dayNum = int.parse(DateFormat('dd').format(date));

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _getVietnameseDayLabel(date.weekday),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          CircleAvatar(
            radius: 28,
            backgroundColor: isSelected
                ? const Color(0xFF0EA5E9)
                : Colors.grey.shade100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MM').format(date),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getWeekLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkDate = DateTime(date.year, date.month, date.day);

    final daysDiff = checkDate.difference(today).inDays;

    // Calculate end of current week (Sunday)
    int daysUntilSunday = 7 - now.weekday;

    if (daysDiff >= 0 && daysDiff <= daysUntilSunday) {
      return 'Tuần này';
    } else {
      return 'Tuần sau';
    }
  }

  String _getVietnameseDayLabel(int weekday) {
    // weekday: 1 = Monday, 7 = Sunday
    const labels = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return labels[weekday];
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
