import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' hide Column, Row;
import 'package:open_filex/open_filex.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/analytical_report_models.dart';
import 'package:intl/intl.dart';

// Conditional import for web download
import 'web_download_stub.dart' if (dart.library.html) 'web_download_web.dart';

/// Service xuất báo cáo phân tích ra file Excel với 3 sheets
/// - Sheet 1: TỔNG QUAN (Overview) - KPIs + Chi tiết theo ngày
/// - Sheet 2: SẢN PHẨM (Products) - Top bán chạy + Hoàn trả
/// - Sheet 3: KHÁCH HÀNG (Customers) - VIP + Phân bổ khu vực
class AnalyticalReportExcelService {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'đ',
    decimalDigits: 0,
  );
  final NumberFormat _numberFormat = NumberFormat('#,###', 'vi_VN');

  /// Xuất báo cáo phân tích ra Excel
  ///
  /// [overviewData] - Dữ liệu tổng quan
  /// [productData] - Dữ liệu sản phẩm
  /// [customerData] - Dữ liệu khách hàng
  /// [dateRangeLabel] - Nhãn khoảng thời gian
  /// [startDate] - Ngày bắt đầu
  /// [endDate] - Ngày kết thúc
  ///
  /// Returns: true nếu thành công, false nếu thất bại
  Future<bool> exportAnalyticalReport({
    OverviewResponse? overviewData,
    ProductResponse? productData,
    CustomerResponse? customerData,
    required String dateRangeLabel,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      print('[ExcelExport] 📊 Bắt đầu xuất báo cáo Excel');

      // Tạo Workbook
      final Workbook workbook = Workbook();

      // Xóa sheet mặc định
      workbook.worksheets.clear();

      // ==================== SHEET 1: TỔNG QUAN ====================
      if (overviewData != null) {
        final overviewSheet = workbook.worksheets.add();
        overviewSheet.name = 'TỔNG QUAN';
        _createOverviewSheet(
          overviewSheet,
          overviewData,
          dateRangeLabel,
          startDate,
          endDate,
        );
        print('[ExcelExport] ✅ Đã tạo sheet TỔNG QUAN');
      }

      // ==================== SHEET 2: SẢN PHẨM ====================
      if (productData != null) {
        final productSheet = workbook.worksheets.add();
        productSheet.name = 'SẢN PHẨM';
        _createProductSheet(productSheet, productData, dateRangeLabel);
        print('[ExcelExport] ✅ Đã tạo sheet SẢN PHẨM');
      }

      // ==================== SHEET 3: KHÁCH HÀNG ====================
      if (customerData != null) {
        final customerSheet = workbook.worksheets.add();
        customerSheet.name = 'KHÁCH HÀNG';
        _createCustomerSheet(customerSheet, customerData, dateRangeLabel);
        print('[ExcelExport] ✅ Đã tạo sheet KHÁCH HÀNG');
      }

      // Lưu file
      final List<int> bytes = workbook.saveAsStream();
      workbook.dispose();

      await _saveAndOpenFile(bytes, dateRangeLabel);

      print('[ExcelExport] ✅ Xuất Excel thành công');
      return true;
    } catch (e) {
      print('[ExcelExport] ❌ Lỗi xuất Excel: $e');
      return false;
    }
  }

  // ==================== SHEET 1: TỔNG QUAN ====================

  void _createOverviewSheet(
    Worksheet sheet,
    OverviewResponse data,
    String dateRangeLabel,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    int currentRow = 1;

    // ========== HEADER ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final titleCell = sheet.getRangeByIndex(currentRow, 1);
    titleCell.setText('BÁO CÁO PHÂN TÍCH TÀI CHÍNH');
    titleCell.cellStyle.fontSize = 16;
    titleCell.cellStyle.bold = true;
    titleCell.cellStyle.hAlign = HAlignType.center;
    titleCell.cellStyle.vAlign = VAlignType.center;
    titleCell.cellStyle.backColor = '#4CAF50';
    titleCell.cellStyle.fontColor = '#FFFFFF';
    sheet.setRowHeightInPixels(currentRow, 35);
    currentRow++;

    // Thời gian
    sheet.getRangeByIndex(currentRow, 1).setText('Thời gian:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet.getRangeByIndex(currentRow, 2, currentRow, 5).merge();
    sheet.getRangeByIndex(currentRow, 2).setText(dateRangeLabel);
    currentRow++;

    // Ngày xuất
    sheet.getRangeByIndex(currentRow, 1).setText('Ngày xuất:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet.getRangeByIndex(currentRow, 2, currentRow, 5).merge();
    sheet
        .getRangeByIndex(currentRow, 2)
        .setText(_dateTimeFormat.format(DateTime.now()));
    currentRow += 2;

    // ========== I. CHỈ SỐ CHÍNH (KPIs) ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final kpiTitleCell = sheet.getRangeByIndex(currentRow, 1);
    kpiTitleCell.setText('I. CHỈ SỐ CHÍNH (KPIs)');
    kpiTitleCell.cellStyle.fontSize = 13;
    kpiTitleCell.cellStyle.bold = true;
    kpiTitleCell.cellStyle.backColor = '#E8F5E9';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    // Row 1: Tổng Doanh thu | AOV
    sheet.getRangeByIndex(currentRow, 1).setText('Tổng Doanh thu');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 2)
        .setText(_currencyFormat.format(data.totalRevenue));
    sheet.getRangeByIndex(currentRow, 3).setText('AOV (TB đơn)');
    sheet.getRangeByIndex(currentRow, 3).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 4)
        .setText(_currencyFormat.format(data.aov));
    currentRow++;

    // Row 2: Tổng Đơn hàng | TB Doanh thu/Ngày
    sheet.getRangeByIndex(currentRow, 1).setText('Tổng Đơn hàng');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 2)
        .setText(_numberFormat.format(data.totalOrders));
    sheet.getRangeByIndex(currentRow, 3).setText('TB Doanh thu/Ngày');
    sheet.getRangeByIndex(currentRow, 3).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 4)
        .setText(_currencyFormat.format(data.avgDailyRevenue));
    currentRow += 2;

    // ========== II. CHI TIẾT THEO THÁNG ==========
    if (data.monthlyRevenueData.isNotEmpty) {
      sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
      final monthlyTitleCell = sheet.getRangeByIndex(currentRow, 1);
      monthlyTitleCell.setText('II. CHI TIẾT THEO THÁNG');
      monthlyTitleCell.cellStyle.fontSize = 13;
      monthlyTitleCell.cellStyle.bold = true;
      monthlyTitleCell.cellStyle.backColor = '#E8F5E9';
      sheet.setRowHeightInPixels(currentRow, 25);
      currentRow++;

      // Header table
      final monthlyHeaders = [
        'Tháng',
        'Số đơn',
        'Doanh thu',
        'AOV',
        'Tỷ trọng (%)',
      ];
      for (int i = 0; i < monthlyHeaders.length; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(monthlyHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#C8E6C9';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Data rows
      final totalRevenue = data.totalRevenue;
      for (final monthData in data.monthlyRevenueData) {
        final aov = monthData.orderCount > 0
            ? monthData.revenue / monthData.orderCount
            : 0.0;
        final percentage = totalRevenue > 0
            ? (monthData.revenue / totalRevenue) * 100
            : 0.0;

        // Format month label: "T1" → "Tháng 1"
        final monthLabel = monthData.month.startsWith('T')
            ? 'Tháng ${monthData.month.substring(1)}'
            : monthData.month;
        sheet.getRangeByIndex(currentRow, 1).setText(monthLabel);
        sheet
            .getRangeByIndex(currentRow, 2)
            .setText(_numberFormat.format(monthData.orderCount));
        sheet
            .getRangeByIndex(currentRow, 3)
            .setText(_currencyFormat.format(monthData.revenue));
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText(_currencyFormat.format(aov));
        sheet
            .getRangeByIndex(currentRow, 5)
            .setText('${percentage.toStringAsFixed(1)}%');

        // Apply borders
        for (int i = 1; i <= 5; i++) {
          sheet.getRangeByIndex(currentRow, i).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }
        currentRow++;
      }

      // Tổng cộng
      final cell = sheet.getRangeByIndex(currentRow, 1);
      cell.setText('Tổng cộng');
      cell.cellStyle.bold = true;
      cell.cellStyle.backColor = '#A5D6A7';
      sheet
          .getRangeByIndex(currentRow, 2)
          .setText(_numberFormat.format(data.totalOrders));
      sheet.getRangeByIndex(currentRow, 2).cellStyle.bold = true;
      sheet
          .getRangeByIndex(currentRow, 3)
          .setText(_currencyFormat.format(totalRevenue));
      sheet.getRangeByIndex(currentRow, 3).cellStyle.bold = true;
      sheet.getRangeByIndex(currentRow, 5).setText('100%');
      sheet.getRangeByIndex(currentRow, 5).cellStyle.bold = true;
      for (int i = 1; i <= 5; i++) {
        sheet.getRangeByIndex(currentRow, i).cellStyle.borders.all.lineStyle =
            LineStyle.thin;
      }
      currentRow += 2;
    }

    // ========== III. CHI TIẾT THEO NGÀY ==========
    if (data.dailyOperationData.isNotEmpty) {
      sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
      final dailyTitleCell = sheet.getRangeByIndex(currentRow, 1);
      dailyTitleCell.setText('III. CHI TIẾT THEO NGÀY');
      dailyTitleCell.cellStyle.fontSize = 13;
      dailyTitleCell.cellStyle.bold = true;
      dailyTitleCell.cellStyle.backColor = '#E8F5E9';
      sheet.setRowHeightInPixels(currentRow, 25);
      currentRow++;

      // Header table
      final dailyHeaders = [
        'Ngày',
        'Số đơn',
        'Doanh thu',
        'AOV',
        'Tỷ trọng (%)',
      ];
      for (int i = 0; i < dailyHeaders.length; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(dailyHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#C8E6C9';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Data rows
      final totalRevenue = data.totalRevenue;
      for (final dayData in data.dailyOperationData) {
        final percentage = totalRevenue > 0
            ? (dayData.revenue / totalRevenue) * 100
            : 0.0;

        sheet
            .getRangeByIndex(currentRow, 1)
            .setText(_dateFormat.format(dayData.date));
        sheet
            .getRangeByIndex(currentRow, 2)
            .setText(_numberFormat.format(dayData.orderCount));
        sheet
            .getRangeByIndex(currentRow, 3)
            .setText(_currencyFormat.format(dayData.revenue));
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText(_currencyFormat.format(dayData.aov));
        sheet
            .getRangeByIndex(currentRow, 5)
            .setText('${percentage.toStringAsFixed(1)}%');

        // Apply borders
        for (int i = 1; i <= 5; i++) {
          sheet.getRangeByIndex(currentRow, i).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }
        currentRow++;
      }
    }

    // Auto-fit columns
    _autoFitOverviewColumns(sheet);
  }

  void _autoFitOverviewColumns(Worksheet sheet) {
    sheet.getRangeByName('A1').columnWidth = 20; // Labels
    sheet.getRangeByName('B1').columnWidth = 18; // Values
    sheet.getRangeByName('C1').columnWidth = 20; // Labels
    sheet.getRangeByName('D1').columnWidth = 18; // Values
    sheet.getRangeByName('E1').columnWidth = 15; // Percentage
  }

  // ==================== SHEET 2: SẢN PHẨM ====================

  void _createProductSheet(
    Worksheet sheet,
    ProductResponse data,
    String dateRangeLabel,
  ) {
    int currentRow = 1;

    // ========== HEADER ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final titleCell = sheet.getRangeByIndex(currentRow, 1);
    titleCell.setText('HIỆU SUẤT SẢN PHẨM');
    titleCell.cellStyle.fontSize = 16;
    titleCell.cellStyle.bold = true;
    titleCell.cellStyle.hAlign = HAlignType.center;
    titleCell.cellStyle.vAlign = VAlignType.center;
    titleCell.cellStyle.backColor = '#2196F3';
    titleCell.cellStyle.fontColor = '#FFFFFF';
    sheet.setRowHeightInPixels(currentRow, 35);
    currentRow++;

    // Thời gian
    sheet.getRangeByIndex(currentRow, 1).setText('Thời gian:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet.getRangeByIndex(currentRow, 2, currentRow, 5).merge();
    sheet.getRangeByIndex(currentRow, 2).setText(dateRangeLabel);
    currentRow += 2;

    // ========== I. TOP SẢN PHẨM BÁN CHẠY ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final topTitleCell = sheet.getRangeByIndex(currentRow, 1);
    topTitleCell.setText('I. TOP SẢN PHẨM BÁN CHẠY (Theo Doanh thu)');
    topTitleCell.cellStyle.fontSize = 13;
    topTitleCell.cellStyle.bold = true;
    topTitleCell.cellStyle.backColor = '#E3F2FD';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    if (data.topProducts.isNotEmpty) {
      // Header table
      final topHeaders = [
        'STT',
        'Tên sản phẩm',
        'Danh mục',
        'SL Bán (items)',
        'Doanh thu',
      ];
      for (int i = 0; i < topHeaders.length; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(topHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#BBDEFB';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Data rows
      for (int i = 0; i < data.topProducts.length; i++) {
        final product = data.topProducts[i];

        sheet.getRangeByIndex(currentRow, 1).setNumber((i + 1).toDouble());
        sheet.getRangeByIndex(currentRow, 2).setText(product.productName);
        sheet.getRangeByIndex(currentRow, 3).setText(product.categoryName);
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText(_numberFormat.format(product.quantitySold));
        sheet
            .getRangeByIndex(currentRow, 5)
            .setText(_currencyFormat.format(product.revenue));

        // Apply borders
        for (int j = 1; j <= 5; j++) {
          sheet.getRangeByIndex(currentRow, j).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }

        // Highlight top 3
        if (i < 3) {
          final color = i == 0
              ? '#FFD700'
              : i == 1
              ? '#C0C0C0'
              : '#CD7F32';
          for (int j = 1; j <= 5; j++) {
            sheet.getRangeByIndex(currentRow, j).cellStyle.backColor = color;
          }
        }

        currentRow++;
      }
      currentRow += 2;
    } else {
      sheet.getRangeByIndex(currentRow, 1).setText('Không có dữ liệu');
      currentRow += 2;
    }

    // ========== II. SẢN PHẨM HOÀN TRẢ (CẢNH BÁO) ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final returnTitleCell = sheet.getRangeByIndex(currentRow, 1);
    returnTitleCell.setText('II. SẢN PHẨM HOÀN TRẢ (CẢNH BÁO)');
    returnTitleCell.cellStyle.fontSize = 13;
    returnTitleCell.cellStyle.bold = true;
    returnTitleCell.cellStyle.backColor = '#FFEBEE';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    if (data.returnedProducts.isNotEmpty) {
      // Header table
      final returnHeaders = [
        'STT',
        'Tên sản phẩm',
        'Số đơn hoàn (orders)',
        'Tỷ lệ hoàn (%)',
        // 'Lý do chính', // Commented out - không có dữ liệu từ backend
      ];
      for (int i = 0; i < returnHeaders.length; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(returnHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#FFCDD2';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Data rows
      for (int i = 0; i < data.returnedProducts.length; i++) {
        final product = data.returnedProducts[i];

        sheet.getRangeByIndex(currentRow, 1).setNumber((i + 1).toDouble());
        sheet.getRangeByIndex(currentRow, 2).setText(product.productName);
        sheet
            .getRangeByIndex(currentRow, 3)
            .setText(_numberFormat.format(product.returnCount));
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText('${product.returnRate.toStringAsFixed(1)}%');
        // sheet
        //     .getRangeByIndex(currentRow, 5)
        //     .setText(product.topReturnReason ?? 'N/A'); // Commented out

        // Apply borders (4 columns instead of 5)
        for (int j = 1; j <= 4; j++) {
          sheet.getRangeByIndex(currentRow, j).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }

        // Highlight high return rate (>10%) - 4 columns instead of 5
        if (product.returnRate > 10) {
          for (int j = 1; j <= 4; j++) {
            sheet.getRangeByIndex(currentRow, j).cellStyle.backColor =
                '#FFCDD2';
          }
        }

        currentRow++;
      }
    } else {
      sheet.getRangeByIndex(currentRow, 1).setText('Không có dữ liệu hoàn trả');
      currentRow++;
    }
    //
    // Auto-fit columns
    _autoFitProductColumns(sheet);
  }

  void _autoFitProductColumns(Worksheet sheet) {
    sheet.getRangeByName('A1').columnWidth = 8; // STT
    sheet.getRangeByName('B1').columnWidth = 30; // Tên sản phẩm
    sheet.getRangeByName('C1').columnWidth = 20; // Danh mục / Số đơn hoàn
    sheet.getRangeByName('D1').columnWidth = 18; // SL / Tỷ lệ hoàn
    sheet.getRangeByName('E1').columnWidth = 25; // Doanh thu
  }

  // ==================== SHEET 3: KHÁCH HÀNG ====================

  void _createCustomerSheet(
    Worksheet sheet,
    CustomerResponse data,
    String dateRangeLabel,
  ) {
    int currentRow = 1;

    // ========== HEADER ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final titleCell = sheet.getRangeByIndex(currentRow, 1);
    titleCell.setText('PHÂN TÍCH KHÁCH HÀNG');
    titleCell.cellStyle.fontSize = 16;
    titleCell.cellStyle.bold = true;
    titleCell.cellStyle.hAlign = HAlignType.center;
    titleCell.cellStyle.vAlign = VAlignType.center;
    titleCell.cellStyle.backColor = '#9C27B0';
    titleCell.cellStyle.fontColor = '#FFFFFF';
    sheet.setRowHeightInPixels(currentRow, 35);
    currentRow++;

    // Thời gian
    sheet.getRangeByIndex(currentRow, 1).setText('Thời gian:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet.getRangeByIndex(currentRow, 2, currentRow, 5).merge();
    sheet.getRangeByIndex(currentRow, 2).setText(dateRangeLabel);
    currentRow += 2;

    // ========== I. CHỈ SỐ KHÁCH MỚI ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final newCustomerTitleCell = sheet.getRangeByIndex(currentRow, 1);
    newCustomerTitleCell.setText('I. CHỈ SỐ KHÁCH HÀNG MỚI');
    newCustomerTitleCell.cellStyle.fontSize = 13;
    newCustomerTitleCell.cellStyle.bold = true;
    newCustomerTitleCell.cellStyle.backColor = '#F3E5F5';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    sheet.getRangeByIndex(currentRow, 1).setText('Khách hàng mới:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 2)
        .setText(_numberFormat.format(data.newCustomerCount));
    sheet.getRangeByIndex(currentRow, 3).setText('(Đăng ký trong kỳ báo cáo)');
    currentRow++;

    sheet.getRangeByIndex(currentRow, 1).setText('Tỷ lệ khách mới:');
    sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
    sheet
        .getRangeByIndex(currentRow, 2)
        .setText('${data.newCustomerRate.toStringAsFixed(1)}%');
    sheet
        .getRangeByIndex(currentRow, 3)
        .setText('(So với tổng khách trong hệ thống)');
    currentRow += 2;

    // ========== II. TOP KHÁCH HÀNG VIP ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final vipTitleCell = sheet.getRangeByIndex(currentRow, 1);
    vipTitleCell.setText('II. TOP KHÁCH HÀNG VIP (Theo Tổng Chi tiêu)');
    vipTitleCell.cellStyle.fontSize = 13;
    vipTitleCell.cellStyle.bold = true;
    vipTitleCell.cellStyle.backColor = '#F3E5F5';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    if (data.vipCustomers.isNotEmpty) {
      // Header table
      final vipHeaders = [
        'Hạng',
        'Tên khách hàng',
        'Email',
        'Số đơn',
        'Tổng chi tiêu',
      ];
      for (int i = 0; i < vipHeaders.length; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(vipHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#E1BEE7';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Data rows
      for (int i = 0; i < data.vipCustomers.length; i++) {
        final customer = data.vipCustomers[i];

        sheet.getRangeByIndex(currentRow, 1).setNumber((i + 1).toDouble());
        sheet.getRangeByIndex(currentRow, 2).setText(customer.name);
        sheet.getRangeByIndex(currentRow, 3).setText(customer.email);
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText(_numberFormat.format(customer.orderCount));
        sheet
            .getRangeByIndex(currentRow, 5)
            .setText(_currencyFormat.format(customer.totalSpent));

        // Apply borders
        for (int j = 1; j <= 5; j++) {
          sheet.getRangeByIndex(currentRow, j).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }

        // Highlight top 3
        if (i < 3) {
          final color = i == 0
              ? '#FFD700'
              : i == 1
              ? '#C0C0C0'
              : '#CD7F32';
          for (int j = 1; j <= 5; j++) {
            sheet.getRangeByIndex(currentRow, j).cellStyle.backColor = color;
          }
        }

        currentRow++;
      }
      currentRow += 2;
    } else {
      sheet.getRangeByIndex(currentRow, 1).setText('Không có dữ liệu');
      currentRow += 2;
    }

    // ========== III. PHÂN BỔ THEO KHU VỰC ==========
    sheet.getRangeByIndex(currentRow, 1, currentRow, 5).merge();
    final regionTitleCell = sheet.getRangeByIndex(currentRow, 1);
    regionTitleCell.setText('III. PHÂN BỔ THEO KHU VỰC');
    regionTitleCell.cellStyle.fontSize = 13;
    regionTitleCell.cellStyle.bold = true;
    regionTitleCell.cellStyle.backColor = '#F3E5F5';
    sheet.setRowHeightInPixels(currentRow, 25);
    currentRow++;

    if (data.customersByRegion.isNotEmpty) {
      // Header table
      final regionHeaders = [
        'STT',
        'Khu vực',
        'Số lượng khách',
        'Tỷ lệ (%)',
        '',
      ];
      for (int i = 0; i < regionHeaders.length - 1; i++) {
        final cell = sheet.getRangeByIndex(currentRow, i + 1);
        cell.setText(regionHeaders[i]);
        cell.cellStyle.bold = true;
        cell.cellStyle.backColor = '#E1BEE7';
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
      currentRow++;

      // Ghi chú
      sheet
          .getRangeByIndex(currentRow - 1, 5)
          .setText('(Khách có hoạt động trong kỳ)');
      sheet.getRangeByIndex(currentRow - 1, 5).cellStyle.fontSize = 9;

      // Data rows
      for (int i = 0; i < data.customersByRegion.length; i++) {
        final region = data.customersByRegion[i];

        sheet.getRangeByIndex(currentRow, 1).setNumber((i + 1).toDouble());
        sheet.getRangeByIndex(currentRow, 2).setText(region.province);
        sheet
            .getRangeByIndex(currentRow, 3)
            .setText(_numberFormat.format(region.count));
        sheet
            .getRangeByIndex(currentRow, 4)
            .setText('${region.percentage.toStringAsFixed(1)}%');

        // Apply borders
        for (int j = 1; j <= 4; j++) {
          sheet.getRangeByIndex(currentRow, j).cellStyle.borders.all.lineStyle =
              LineStyle.thin;
        }

        currentRow++;
      }

      // Tổng
      sheet.getRangeByIndex(currentRow, 1, currentRow, 2).merge();
      sheet.getRangeByIndex(currentRow, 1).setText('Tổng cộng');
      sheet.getRangeByIndex(currentRow, 1).cellStyle.bold = true;
      sheet.getRangeByIndex(currentRow, 1).cellStyle.backColor = '#CE93D8';

      final totalCustomers = data.customersByRegion.fold<int>(
        0,
        (sum, r) => sum + r.count,
      );
      sheet
          .getRangeByIndex(currentRow, 3)
          .setText(_numberFormat.format(totalCustomers));
      sheet.getRangeByIndex(currentRow, 3).cellStyle.bold = true;
      sheet.getRangeByIndex(currentRow, 4).setText('100%');
      sheet.getRangeByIndex(currentRow, 4).cellStyle.bold = true;

      for (int j = 1; j <= 4; j++) {
        sheet.getRangeByIndex(currentRow, j).cellStyle.borders.all.lineStyle =
            LineStyle.thin;
      }
    } else {
      sheet.getRangeByIndex(currentRow, 1).setText('Không có dữ liệu');
    }

    // Auto-fit columns
    _autoFitCustomerColumns(sheet);
  }

  void _autoFitCustomerColumns(Worksheet sheet) {
    sheet.getRangeByName('A1').columnWidth = 8; // STT/Hạng
    sheet.getRangeByName('B1').columnWidth = 25; // Tên/Khu vực
    sheet.getRangeByName('C1').columnWidth = 30; // Email/SL
    sheet.getRangeByName('D1').columnWidth = 15; // Số đơn/Tỷ lệ
    sheet.getRangeByName('E1').columnWidth = 20; // Chi tiêu/Ghi chú
  }

  // ==================== SAVE & OPEN FILE ====================

  Future<void> _saveAndOpenFile(List<int> bytes, String dateRangeLabel) async {
    final fileName =
        'BaoCao_PhanTich_${dateRangeLabel.replaceAll('/', '-').replaceAll(' ', '_')}.xlsx';

    if (kIsWeb) {
      // ========== WEB: Download file ==========
      await saveAndLaunchFile(bytes, fileName);
      print('[ExcelExport] ✅ Web: Đã tải file $fileName');
    } else {
      // ========== DESKTOP/MOBILE: Save to documents ==========
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/$fileName';
      final file = File(path);

      await file.writeAsBytes(bytes, flush: true);
      print('[ExcelExport] ✅ Desktop: Đã lưu file tại $path');

      // Mở file
      await OpenFilex.open(path);
    }
  }
}
