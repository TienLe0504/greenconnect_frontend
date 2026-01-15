import 'dart:io';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:excel/excel.dart' as xl;
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/report_models.dart';

// Conditional import for web download
import 'package:green_connect/manage/products/services/web_download_stub.dart'
    if (dart.library.html) 'package:green_connect/manage/products/services/web_download_web.dart';

/// Service để xuất báo cáo Excel tổng hợp
class ReportExcelExportService {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'đ',
    decimalDigits: 0,
  );

  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  final DateFormat _fileNameDateFormat = DateFormat('ddMMyyyy');

  /// Xuất báo cáo tổng hợp ra file Excel
  ///
  /// [dashboardData] - Dữ liệu từ dashboard (KPI, charts, tables)
  /// [reportData] - Dữ liệu từ report (advanced analytics)
  /// [dateRange] - Khoảng thời gian báo cáo
  ///
  /// Returns: true nếu thành công, false nếu thất bại
  Future<bool> exportFullReport({
    required DashboardData dashboardData,
    ReportData? reportData,
    required DateTimeRange dateRange,
  }) async {
    try {
      print('[ReportExcel] 📊 Bắt đầu tạo báo cáo Excel...');

      // 1. Tạo workbook mới
      final xl.Excel excel = xl.Excel.createExcel();

      // 2. Xóa sheet mặc định
      excel.delete('Sheet1');

      // 3. Tạo các sheet
      _createOverviewSheet(excel, dashboardData, dateRange);
      _createDailyRevenueSheet(excel, dashboardData);
      _createProductsAndCategoriesSheet(excel, dashboardData);
      _createCustomersSheet(excel, reportData);
      _createOrderStatusSheet(excel, dashboardData);

      // 4. Encode và lưu file
      final List<int>? bytes = excel.encode();
      if (bytes == null) {
        print('[ReportExcel] ❌ Không thể encode Excel file');
        return false;
      }

      print('[ReportExcel] 📦 File size: ${bytes.length} bytes');

      // 5. Tạo tên file
      final fileName = _generateFileName(dateRange);

      // 6. Tải file về
      await _saveAndOpenFile(bytes, fileName);

      print('[ReportExcel] ✅ Xuất báo cáo thành công!');
      return true;
    } catch (e, stackTrace) {
      print('[ReportExcel] ❌ Lỗi khi xuất báo cáo: $e');
      print('[ReportExcel] Stack trace: $stackTrace');
      return false;
    }
  }

  /// Tạo tên file theo định dạng: BaoCao_TongQuan_[TuNgay]_[DenNgay].xlsx
  String _generateFileName(DateTimeRange dateRange) {
    final fromDate = _fileNameDateFormat.format(dateRange.start);
    final toDate = _fileNameDateFormat.format(dateRange.end);
    return 'BaoCao_TongQuan_${fromDate}_${toDate}.xlsx';
  }

  /// Sheet 1: Tổng quan (Overview)
  void _createOverviewSheet(
    xl.Excel excel,
    DashboardData data,
    DateTimeRange dateRange,
  ) {
    final sheet = excel['Tong quan'];

    int currentRow = 0;

    // === TIÊU ĐỀ VÀ THỜI GIAN ===
    _setCellValue(sheet, 0, currentRow, 'BÁO CÁO TỔNG QUAN KINH DOANH');
    _applyCellStyle(sheet, 0, currentRow, _titleStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow++;

    _setCellValue(
      sheet,
      0,
      currentRow,
      'Thời gian: ${_dateFormat.format(dateRange.start)} - ${_dateFormat.format(dateRange.end)}',
    );
    _applyCellStyle(sheet, 0, currentRow, _subtitleStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow += 2;

    // === PHẦN 1: CHỈ SỐ KPI CHÍNH ===
    _setCellValue(sheet, 0, currentRow, 'CHỈ SỐ KINH DOANH CHÍNH');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow++;

    final stats = data.comparisonStats;
    if (stats != null) {
      // Header bảng KPI
      final kpiHeaders = ['CHỈ SỐ', 'GIÁ TRỊ', 'SO VỚI KỲ TRƯỚC', 'BIẾN ĐỘNG'];
      for (int i = 0; i < kpiHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, kpiHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu KPI
      final kpiData = [
        [
          'Tổng doanh thu',
          _currencyFormat.format(stats.currentRevenue),
          _currencyFormat.format(stats.previousRevenue),
          '${stats.revenueTrend.toStringAsFixed(1)}%',
        ],
        [
          'Tổng đơn hàng',
          '${stats.currentOrders}',
          '${stats.previousOrders}',
          '${stats.ordersTrend.toStringAsFixed(1)}%',
        ],
        [
          'Khách hàng mới',
          '${stats.currentNewCustomers}',
          '${stats.previousNewCustomers}',
          '${stats.newCustomersTrend.toStringAsFixed(1)}%',
        ],
        [
          'Đánh giá trung bình',
          stats.currentAverageRating.toStringAsFixed(1),
          stats.previousAverageRating.toStringAsFixed(1),
          '${stats.ratingTrend.toStringAsFixed(1)}%',
        ],
      ];

      for (final row in kpiData) {
        for (int i = 0; i < row.length; i++) {
          _setCellValue(sheet, i, currentRow, row[i]);
          _applyCellStyle(sheet, i, currentRow, _dataStyle);
        }
        currentRow++;
      }
    }

    currentRow += 2;

    // === PHẦN 2: TRẠNG THÁI ĐƠN HÀNG ===
    _setCellValue(sheet, 0, currentRow, 'TỔNG HỢP TRẠNG THÁI ĐƠN HÀNG');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow++;

    if (data.orderStatusChart != null) {
      // Header
      final statusHeaders = ['TRẠNG THÁI', 'SỐ LƯỢNG', 'TỶ LỆ', 'TỔNG GIÁ TRỊ'];
      for (int i = 0; i < statusHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, statusHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      for (final status in data.orderStatusChart!.statusCounts) {
        _setCellValue(sheet, 0, currentRow, status.statusLabel);
        _setCellValue(sheet, 1, currentRow, status.count);
        _setCellValue(
          sheet,
          2,
          currentRow,
          '${status.percentage.toStringAsFixed(1)}%',
        );
        _setCellValue(sheet, 3, currentRow, 'N/A');

        for (int i = 0; i < 4; i++) {
          _applyCellStyle(sheet, i, currentRow, _dataStyle);
        }
        currentRow++;
      }

      // Tổng cộng
      _setCellValue(sheet, 0, currentRow, 'TỔNG CỘNG');
      _setCellValue(sheet, 1, currentRow, data.orderStatusChart!.totalOrders);
      _setCellValue(sheet, 2, currentRow, '100%');
      _setCellValue(sheet, 3, currentRow, 'N/A');
      for (int i = 0; i < 4; i++) {
        _applyCellStyle(sheet, i, currentRow, _totalStyle);
      }
    }

    // Set column widths
    sheet.setColumnWidth(0, 30);
    sheet.setColumnWidth(1, 20);
    sheet.setColumnWidth(2, 20);
    sheet.setColumnWidth(3, 20);
    sheet.setColumnWidth(4, 20);
    sheet.setColumnWidth(5, 20);

    print('[ReportExcel] ✅ Sheet "Tổng quan" đã được tạo');
  }

  /// Sheet 2: Doanh thu theo ngày (Daily Revenue)
  void _createDailyRevenueSheet(xl.Excel excel, DashboardData data) {
    final sheet = excel['Doanh thu theo ngay'];

    if (data.revenueChart == null || data.revenueChart!.dailyRevenues.isEmpty) {
      _setCellValue(sheet, 0, 0, 'Không có dữ liệu doanh thu');
      return;
    }

    int currentRow = 0;

    // Tiêu đề
    _setCellValue(sheet, 0, currentRow, 'DOANH THU THEO NGÀY');
    _applyCellStyle(sheet, 0, currentRow, _titleStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: currentRow),
    );
    currentRow += 2;

    // Header
    final headers = ['NGÀY', 'DOANH THU', 'SỐ ĐƠN HÀNG'];
    for (int i = 0; i < headers.length; i++) {
      _setCellValue(sheet, i, currentRow, headers[i]);
      _applyCellStyle(sheet, i, currentRow, _headerStyle);
    }
    currentRow++;

    // Dữ liệu
    double totalRevenue = 0;
    int totalOrders = 0;

    for (final item in data.revenueChart!.dailyRevenues) {
      _setCellValue(
        sheet,
        0,
        currentRow,
        item.date,
      ); // date is already a String
      _setCellValue(sheet, 1, currentRow, item.revenue);
      _setCellValue(sheet, 2, currentRow, item.orderCount);

      _applyCellStyle(sheet, 0, currentRow, _dataStyle);
      _applyCellStyle(sheet, 1, currentRow, _currencyStyle);
      _applyCellStyle(sheet, 2, currentRow, _dataStyle);

      totalRevenue += item.revenue;
      totalOrders += item.orderCount;
      currentRow++;
    }

    // Tổng cộng
    _setCellValue(sheet, 0, currentRow, 'TỔNG CỘNG');
    _setCellValue(sheet, 1, currentRow, totalRevenue);
    _setCellValue(sheet, 2, currentRow, totalOrders);

    _applyCellStyle(sheet, 0, currentRow, _totalStyle);
    _applyCellStyle(sheet, 1, currentRow, _totalCurrencyStyle);
    _applyCellStyle(sheet, 2, currentRow, _totalStyle);

    // Set column widths
    sheet.setColumnWidth(0, 15);
    sheet.setColumnWidth(1, 20);
    sheet.setColumnWidth(2, 15);

    print('[ReportExcel] ✅ Sheet "Doanh thu theo ngày" đã được tạo');
  }

  /// Sheet 3: Sản phẩm & Danh mục (Products & Categories)
  void _createProductsAndCategoriesSheet(xl.Excel excel, DashboardData data) {
    final sheet = excel['San pham & Danh muc'];

    int currentRow = 0;

    // === PHẦN 1: TOP SẢN PHẨM BÁN CHẠY ===
    _setCellValue(sheet, 0, currentRow, 'TOP SẢN PHẨM BÁN CHẠY');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow += 2;

    if (data.topProducts != null && data.topProducts!.products.isNotEmpty) {
      // Header
      final productHeaders = [
        'STT',
        'TÊN SẢN PHẨM',
        'MÃ SP',
        'ĐÃ BÁN',
        'DOANH THU',
        'TỒN KHO',
      ];
      for (int i = 0; i < productHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, productHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      int index = 1;
      for (final product in data.topProducts!.products) {
        _setCellValue(sheet, 0, currentRow, index);
        _setCellValue(sheet, 1, currentRow, product.productName);
        _setCellValue(sheet, 2, currentRow, product.productId);
        _setCellValue(sheet, 3, currentRow, product.quantitySold);
        _setCellValue(sheet, 4, currentRow, product.revenue);
        _setCellValue(
          sheet,
          5,
          currentRow,
          'N/A',
        ); // stockQuantity not in model

        _applyCellStyle(sheet, 0, currentRow, _dataStyle);
        _applyCellStyle(sheet, 1, currentRow, _dataStyle);
        _applyCellStyle(sheet, 2, currentRow, _dataStyle);
        _applyCellStyle(sheet, 3, currentRow, _dataStyle);
        _applyCellStyle(sheet, 4, currentRow, _currencyStyle);
        _applyCellStyle(sheet, 5, currentRow, _dataStyle);

        index++;
        currentRow++;
      }
    } else {
      _setCellValue(sheet, 0, currentRow, 'Không có dữ liệu sản phẩm');
      currentRow++;
    }

    currentRow += 2;

    // === PHẦN 2: HIỆU QUẢ DANH MỤC ===
    _setCellValue(sheet, 0, currentRow, 'HIỆU QUẢ THEO DANH MỤC');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow),
    );
    currentRow += 2;

    if (data.topCategories != null &&
        data.topCategories!.categories.isNotEmpty) {
      // Header
      final categoryHeaders = [
        'STT',
        'DANH MỤC',
        'SỐ SP ĐÃ BÁN',
        'SỐ LƯỢNG HÀNG BÁN',
        'DOANH THU',
      ];
      for (int i = 0; i < categoryHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, categoryHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      int index = 1;
      for (final category in data.topCategories!.categories) {
        _setCellValue(sheet, 0, currentRow, index);
        _setCellValue(sheet, 1, currentRow, category.categoryName);
        _setCellValue(sheet, 2, currentRow, category.productCount);
        _setCellValue(sheet, 3, currentRow, category.quantitySold);
        _setCellValue(sheet, 4, currentRow, category.revenue);

        _applyCellStyle(sheet, 0, currentRow, _dataStyle);
        _applyCellStyle(sheet, 1, currentRow, _dataStyle);
        _applyCellStyle(sheet, 2, currentRow, _dataStyle);
        _applyCellStyle(sheet, 3, currentRow, _dataStyle);
        _applyCellStyle(sheet, 4, currentRow, _currencyStyle);

        index++;
        currentRow++;
      }
    } else {
      _setCellValue(sheet, 0, currentRow, 'Không có dữ liệu danh mục');
      currentRow++;
    }

    currentRow += 2;

    // === PHẦN 3: TOP NHÀ CUNG CẤP ===
    _setCellValue(sheet, 0, currentRow, 'TOP NHÀ CUNG CẤP');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow),
    );
    currentRow += 2;

    if (data.topSuppliers != null && data.topSuppliers!.suppliers.isNotEmpty) {
      // Header
      final supplierHeaders = [
        'STT',
        'NHÀ CUNG CẤP',
        'SỐ SP',
        'ĐÃ BÁN',
        'DOANH THU',
      ];
      for (int i = 0; i < supplierHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, supplierHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      int index = 1;
      for (final supplier in data.topSuppliers!.suppliers) {
        _setCellValue(sheet, 0, currentRow, index);
        _setCellValue(sheet, 1, currentRow, supplier.supplierName);
        _setCellValue(sheet, 2, currentRow, supplier.productCount);
        _setCellValue(sheet, 3, currentRow, supplier.quantitySold);
        _setCellValue(sheet, 4, currentRow, supplier.revenue);

        _applyCellStyle(sheet, 0, currentRow, _dataStyle);
        _applyCellStyle(sheet, 1, currentRow, _dataStyle);
        _applyCellStyle(sheet, 2, currentRow, _dataStyle);
        _applyCellStyle(sheet, 3, currentRow, _dataStyle);
        _applyCellStyle(sheet, 4, currentRow, _currencyStyle);

        index++;
        currentRow++;
      }
    } else {
      _setCellValue(sheet, 0, currentRow, 'Không có dữ liệu nhà cung cấp');
    }

    // Set column widths
    sheet.setColumnWidth(0, 8);
    sheet.setColumnWidth(1, 35);
    sheet.setColumnWidth(2, 15);
    sheet.setColumnWidth(3, 15);
    sheet.setColumnWidth(4, 20);
    sheet.setColumnWidth(5, 15);

    print('[ReportExcel] ✅ Sheet "Sản phẩm & Danh mục" đã được tạo');
  }

  /// Sheet 4: Khách hàng (Customers)
  void _createCustomersSheet(xl.Excel excel, ReportData? reportData) {
    final sheet = excel['Khach hang'];

    int currentRow = 0;

    // === PHẦN 1: TOP KHÁCH HÀNG VIP ===
    _setCellValue(sheet, 0, currentRow, 'TOP KHÁCH HÀNG VIP');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow),
    );
    currentRow += 2;

    if (reportData?.vipCustomers != null &&
        reportData!.vipCustomers!.customers.isNotEmpty) {
      // Header
      final vipHeaders = [
        'STT',
        'TÊN KHÁCH HÀNG',
        'EMAIL/SĐT',
        'TỔNG CHI TIÊU',
        'SỐ ĐƠN',
        'ĐÁNH GIÁ',
      ];
      for (int i = 0; i < vipHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, vipHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      int index = 1;
      for (final customer in reportData.vipCustomers!.customers) {
        _setCellValue(sheet, 0, currentRow, index);
        _setCellValue(sheet, 1, currentRow, customer.name);
        _setCellValue(
          sheet,
          2,
          currentRow,
          customer.email +
              (customer.phone != null ? ' / ${customer.phone}' : ''),
        );
        _setCellValue(sheet, 3, currentRow, customer.totalSpent);
        _setCellValue(sheet, 4, currentRow, customer.orderCount);
        _setCellValue(
          sheet,
          5,
          currentRow,
          customer.averageRating.toStringAsFixed(1),
        );

        _applyCellStyle(sheet, 0, currentRow, _dataStyle);
        _applyCellStyle(sheet, 1, currentRow, _dataStyle);
        _applyCellStyle(sheet, 2, currentRow, _dataStyle);
        _applyCellStyle(sheet, 3, currentRow, _currencyStyle);
        _applyCellStyle(sheet, 4, currentRow, _dataStyle);
        _applyCellStyle(sheet, 5, currentRow, _dataStyle);

        index++;
        currentRow++;
      }
    } else {
      _setCellValue(sheet, 0, currentRow, 'Không có dữ liệu khách hàng VIP');
      currentRow++;
    }

    currentRow += 2;

    // === PHẦN 2: PHÂN BỔ KHÁCH HÀNG THEO KHU VỰC ===
    _setCellValue(sheet, 0, currentRow, 'PHÂN BỔ THEO KHU VỰC');
    _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow),
    );
    currentRow += 2;

    if (reportData?.customersByRegion != null &&
        reportData!.customersByRegion!.regions.isNotEmpty) {
      // Header
      final regionHeaders = ['STT', 'KHU VỰC', 'SỐ KHÁCH', 'TỶ LỆ'];
      for (int i = 0; i < regionHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, regionHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      int index = 1;
      for (final region in reportData.customersByRegion!.regions) {
        _setCellValue(sheet, 0, currentRow, index);
        _setCellValue(sheet, 1, currentRow, region.region);
        _setCellValue(sheet, 2, currentRow, region.count);
        _setCellValue(
          sheet,
          3,
          currentRow,
          '${region.percentage.toStringAsFixed(1)}%',
        );

        for (int i = 0; i < 4; i++) {
          _applyCellStyle(sheet, i, currentRow, _dataStyle);
        }

        index++;
        currentRow++;
      }
    } else {
      _setCellValue(sheet, 0, currentRow, 'Không có dữ liệu phân bổ khu vực');
      currentRow++;
    }

    currentRow += 2;

    // === PHẦN 3: TỶ LỆ KHÁCH QUAY LẠI ===
    if (reportData != null && reportData.customerRetention != null) {
      _setCellValue(sheet, 0, currentRow, 'TỶ LỆ KHÁCH HÀNG');
      _applyCellStyle(sheet, 0, currentRow, _sectionHeaderStyle);
      sheet.merge(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
        xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow),
      );
      currentRow += 2;

      final retention = reportData.customerRetention!;

      // Header
      final retentionHeaders = ['LOẠI KHÁCH', 'TỶ LỆ'];
      for (int i = 0; i < retentionHeaders.length; i++) {
        _setCellValue(sheet, i, currentRow, retentionHeaders[i]);
        _applyCellStyle(sheet, i, currentRow, _headerStyle);
      }
      currentRow++;

      // Dữ liệu
      _setCellValue(sheet, 0, currentRow, 'Khách quay lại');
      _setCellValue(
        sheet,
        1,
        currentRow,
        '${retention.retentionRate.toStringAsFixed(1)}%',
      );
      _applyCellStyle(sheet, 0, currentRow, _dataStyle);
      _applyCellStyle(sheet, 1, currentRow, _dataStyle);
      currentRow++;

      _setCellValue(sheet, 0, currentRow, 'Khách mới');
      _setCellValue(
        sheet,
        1,
        currentRow,
        '${retention.newCustomerRate.toStringAsFixed(1)}%',
      );
      _applyCellStyle(sheet, 0, currentRow, _dataStyle);
      _applyCellStyle(sheet, 1, currentRow, _dataStyle);
    }

    // Set column widths
    sheet.setColumnWidth(0, 8);
    sheet.setColumnWidth(1, 30);
    sheet.setColumnWidth(2, 25);
    sheet.setColumnWidth(3, 20);
    sheet.setColumnWidth(4, 12);
    sheet.setColumnWidth(5, 12);

    print('[ReportExcel] ✅ Sheet "Khách hàng" đã được tạo');
  }

  /// Sheet 5: Trạng thái đơn hàng (Order Status)
  void _createOrderStatusSheet(xl.Excel excel, DashboardData data) {
    final sheet = excel['Trang thai don'];

    if (data.orderStatusChart == null ||
        data.orderStatusChart!.statusCounts.isEmpty) {
      _setCellValue(sheet, 0, 0, 'Không có dữ liệu trạng thái đơn hàng');
      return;
    }

    int currentRow = 0;

    // Tiêu đề
    _setCellValue(sheet, 0, currentRow, 'PHÂN TÍCH TRẠNG THÁI ĐƠN HÀNG');
    _applyCellStyle(sheet, 0, currentRow, _titleStyle);
    sheet.merge(
      xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
      xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow),
    );
    currentRow += 2;

    // Header
    final headers = ['TRẠNG THÁI', 'SỐ LƯỢNG ĐƠN', 'TỶ LỆ (%)', 'TỔNG GIÁ TRỊ'];
    for (int i = 0; i < headers.length; i++) {
      _setCellValue(sheet, i, currentRow, headers[i]);
      _applyCellStyle(sheet, i, currentRow, _headerStyle);
    }
    currentRow++;

    // Dữ liệu
    for (final status in data.orderStatusChart!.statusCounts) {
      _setCellValue(sheet, 0, currentRow, status.statusLabel);
      _setCellValue(sheet, 1, currentRow, status.count);
      _setCellValue(
        sheet,
        2,
        currentRow,
        '${status.percentage.toStringAsFixed(1)}%',
      );
      _setCellValue(sheet, 3, currentRow, 'N/A');

      _applyCellStyle(sheet, 0, currentRow, _dataStyle);
      _applyCellStyle(sheet, 1, currentRow, _dataStyle);
      _applyCellStyle(sheet, 2, currentRow, _dataStyle);
      _applyCellStyle(sheet, 3, currentRow, _currencyStyle);

      currentRow++;
    }

    // Tổng cộng
    _setCellValue(sheet, 0, currentRow, 'TỔNG CỘNG');
    _setCellValue(sheet, 1, currentRow, data.orderStatusChart!.totalOrders);
    _setCellValue(sheet, 2, currentRow, '100%');
    _setCellValue(sheet, 3, currentRow, 'N/A');

    _applyCellStyle(sheet, 0, currentRow, _totalStyle);
    _applyCellStyle(sheet, 1, currentRow, _totalStyle);
    _applyCellStyle(sheet, 2, currentRow, _totalStyle);
    _applyCellStyle(sheet, 3, currentRow, _totalCurrencyStyle);

    // Set column widths
    sheet.setColumnWidth(0, 25);
    sheet.setColumnWidth(1, 18);
    sheet.setColumnWidth(2, 15);
    sheet.setColumnWidth(3, 20);

    print('[ReportExcel] ✅ Sheet "Trạng thái đơn" đã được tạo');
  }

  /// Lưu file và mở
  Future<void> _saveAndOpenFile(List<int> bytes, String fileName) async {
    try {
      if (kIsWeb) {
        // Web: Tải xuống trực tiếp
        print('[ReportExcel] 🌐 Web platform - downloading file...');
        downloadFileWeb(bytes, fileName);
        print('[ReportExcel] ✅ File đã được tải xuống (Web): $fileName');
      } else {
        // Mobile/Desktop: Lưu vào thư mục Documents
        final Directory directory = await getApplicationDocumentsDirectory();
        final String path = '${directory.path}/$fileName';
        final File file = File(path);

        print('[ReportExcel] 💾 Đang lưu file: $path');
        await file.writeAsBytes(bytes, flush: true);
        print('[ReportExcel] ✅ File đã được lưu: $path');

        // Mở file
        print('[ReportExcel] 📂 Đang mở file...');
        final result = await OpenFilex.open(path);
        print('[ReportExcel] Open result: ${result.message}');
      }
    } catch (e) {
      print('[ReportExcel] ❌ Lỗi khi lưu/mở file: $e');
      rethrow;
    }
  }

  // ==================== HELPER METHODS ====================

  /// Set cell value
  void _setCellValue(xl.Sheet sheet, int col, int row, dynamic value) {
    final cell = sheet.cell(
      xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
    );
    if (value is String) {
      cell.value = xl.TextCellValue(value);
    } else if (value is int) {
      cell.value = xl.IntCellValue(value);
    } else if (value is double) {
      cell.value = xl.DoubleCellValue(value);
    }
  }

  /// Apply cell style
  void _applyCellStyle(xl.Sheet sheet, int col, int row, xl.CellStyle style) {
    final cell = sheet.cell(
      xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
    );
    cell.cellStyle = style;
  }

  // ==================== CELL STYLES ====================

  xl.CellStyle get _titleStyle => xl.CellStyle(
    bold: true,
    fontSize: 14,
    backgroundColorHex: xl.ExcelColor.fromHexString('#2E5090'),
    fontColorHex: xl.ExcelColor.fromHexString('#FFFFFF'),
    horizontalAlign: xl.HorizontalAlign.Center,
    verticalAlign: xl.VerticalAlign.Center,
  );

  xl.CellStyle get _subtitleStyle => xl.CellStyle(
    fontSize: 11,
    italic: true,
    horizontalAlign: xl.HorizontalAlign.Center,
  );

  xl.CellStyle get _sectionHeaderStyle => xl.CellStyle(
    bold: true,
    fontSize: 12,
    backgroundColorHex: xl.ExcelColor.fromHexString('#4472C4'),
    fontColorHex: xl.ExcelColor.fromHexString('#FFFFFF'),
    horizontalAlign: xl.HorizontalAlign.Center,
  );

  xl.CellStyle get _headerStyle => xl.CellStyle(
    bold: true,
    backgroundColorHex: xl.ExcelColor.fromHexString('#D9E1F2'),
    horizontalAlign: xl.HorizontalAlign.Center,
    verticalAlign: xl.VerticalAlign.Center,
  );

  xl.CellStyle get _dataStyle => xl.CellStyle(
    horizontalAlign: xl.HorizontalAlign.Left,
    verticalAlign: xl.VerticalAlign.Center,
  );

  xl.CellStyle get _currencyStyle => xl.CellStyle(
    horizontalAlign: xl.HorizontalAlign.Right,
    verticalAlign: xl.VerticalAlign.Center,
  );

  xl.CellStyle get _totalStyle => xl.CellStyle(
    bold: true,
    backgroundColorHex: xl.ExcelColor.fromHexString('#FFF2CC'),
    horizontalAlign: xl.HorizontalAlign.Center,
    verticalAlign: xl.VerticalAlign.Center,
  );

  xl.CellStyle get _totalCurrencyStyle => xl.CellStyle(
    bold: true,
    backgroundColorHex: xl.ExcelColor.fromHexString('#FFF2CC'),
    horizontalAlign: xl.HorizontalAlign.Right,
    verticalAlign: xl.VerticalAlign.Center,
  );
}
