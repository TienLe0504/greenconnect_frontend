import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' hide Column, Row;
import 'package:open_filex/open_filex.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';

// Conditional import for web download
import 'web_download_stub.dart' if (dart.library.html) 'web_download_web.dart';

/// Service để tạo file Excel mẫu cho import sản phẩm
/// với dropdown validation cho Danh mục và Nhà cung cấp
class ProductExcelTemplateService {
  /// Tạo và tải file Excel mẫu
  ///
  /// [categories] - Danh sách danh mục active
  /// [suppliers] - Danh sách nhà cung cấp active
  ///
  /// Returns: true nếu thành công, false nếu thất bại
  Future<bool> generateAndDownloadTemplate({
    required List<CategoryModel> categories,
    required List<SupplierModel> suppliers,
  }) async {
    try {
      print('[ExcelTemplate] 📊 Bắt đầu tạo file Excel mẫu...');
      print(
        '[ExcelTemplate] Categories: ${categories.length}, Suppliers: ${suppliers.length}',
      );

      // 1. Tạo workbook mới với encoding UTF-8
      final Workbook workbook = Workbook();

      // 2. Tạo sheet chính (Sheet1) - người dùng nhập data vào đây
      final Worksheet mainSheet = workbook.worksheets[0];
      mainSheet.name = 'San pham';

      // 3. Tạo sheet ẩn để chứa data cho dropdown
      final Worksheet categoriesSheet = workbook.worksheets.addWithName(
        'Categories_Data',
      );
      final Worksheet suppliersSheet = workbook.worksheets.addWithName(
        'Suppliers_Data',
      );

      // 4. Ghi data vào sheet ẩn
      _writeCategoriesData(categoriesSheet, categories);
      _writeSuppliersData(suppliersSheet, suppliers);

      // 5. Ẩn 2 sheet data
      categoriesSheet.visibility = WorksheetVisibility.hidden;
      suppliersSheet.visibility = WorksheetVisibility.hidden;

      // 6. Tạo header và format cho sheet chính
      _createHeader(mainSheet);

      // 7. Thêm data validation (dropdown) cho cột Danh mục và NCC
      _addDataValidation(
        mainSheet,
        categories.length,
        suppliers.length,
        categories,
        suppliers,
      );

      // 8. Thêm 4 dòng ví dụ
      _addExampleRows(mainSheet, categories, suppliers);

      // 9. Auto-fit columns
      _autoFitColumns(mainSheet); // 10. Lưu file với encoding UTF-8
      final List<int> bytes = workbook.saveAsStream();
      workbook.dispose();

      print('[ExcelTemplate] 📦 File size: ${bytes.length} bytes');

      // 11. Tải file về
      await _saveAndOpenFile(bytes);

      print('[ExcelTemplate] ✅ Tạo file Excel thành công!');
      return true;
    } catch (e) {
      print('[ExcelTemplate] ❌ Lỗi khi tạo file Excel: $e');
      return false;
    }
  }

  /// Ghi danh sách categories vào sheet ẩn
  void _writeCategoriesData(Worksheet sheet, List<CategoryModel> categories) {
    // Header
    sheet.getRangeByIndex(1, 1).setText('Danh mục');
    sheet.getRangeByIndex(1, 1).cellStyle.bold = true;

    // Data
    for (int i = 0; i < categories.length; i++) {
      sheet.getRangeByIndex(i + 2, 1).setText(categories[i].name);
    }

    print(
      '[ExcelTemplate] ✅ Đã ghi ${categories.length} categories vào sheet ẩn',
    );
  }

  /// Ghi danh sách suppliers vào sheet ẩn
  void _writeSuppliersData(Worksheet sheet, List<SupplierModel> suppliers) {
    // Header
    sheet.getRangeByIndex(1, 1).setText('Nhà cung cấp');
    sheet.getRangeByIndex(1, 1).cellStyle.bold = true;

    // Data
    for (int i = 0; i < suppliers.length; i++) {
      sheet.getRangeByIndex(i + 2, 1).setText(suppliers[i].name);
    }

    print(
      '[ExcelTemplate] ✅ Đã ghi ${suppliers.length} suppliers vào sheet ẩn',
    );
  }

  /// Tạo header cho sheet chính
  void _createHeader(Worksheet sheet) {
    final List<String> headers = [
      'Mã nhóm', // A1
      'Tên sản phẩm', // B1
      'Danh mục', // C1
      'Nhà cung cấp', // D1
      'Mô tả', // E1
      'Slug', // F1
      'Hiển thị (Active)', // G1
      'Nổi bật (Featured)', // H1
      'Link ảnh chính', // I1
      'Link ảnh phụ', // J1
      'Tên biến thể', // K1
      'SKU', // L1
      'Giá gốc', // M1
      'Giảm giá (%)', // N1
      'Tồn kho', // O1
      'Đơn vị tính', // P1
      'Là mặc định', // Q1
    ];

    // Ghi header và format
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.getRangeByIndex(1, i + 1);
      cell.setText(headers[i]);

      // Style cho header
      cell.cellStyle.bold = true;
      cell.cellStyle.fontSize = 11;
      cell.cellStyle.backColor = '#4472C4'; // Màu xanh dương
      cell.cellStyle.fontColor = '#FFFFFF'; // Chữ trắng
      cell.cellStyle.hAlign = HAlignType.center;
      cell.cellStyle.vAlign = VAlignType.center;
    }

    // Set chiều cao cho row header
    sheet.setRowHeightInPixels(1, 25);

    print('[ExcelTemplate] ✅ Đã tạo header');
  }

  /// Thêm data validation (dropdown) cho cột Danh mục và NCC
  void _addDataValidation(
    Worksheet sheet,
    int categoriesCount,
    int suppliersCount,
    List<CategoryModel> categories,
    List<SupplierModel> suppliers,
  ) {
    if (categoriesCount > 0) {
      // Lấy danh sách tên categories
      final categoryNames = categories.map((c) => c.name).toList();

      // Validation cho cột "Danh mục" (C) - từ row 2 đến 100
      // Dùng listOfValues trực tiếp thay vì reference để tránh lỗi encoding
      for (int row = 2; row <= 100; row++) {
        final cell = sheet.getRangeByIndex(row, 3); // Column C
        cell.dataValidation.listOfValues = categoryNames;
      }
      print(
        '[ExcelTemplate] ✅ Đã thêm validation cho cột Danh mục (${categoryNames.length} items)',
      );
    }

    if (suppliersCount > 0) {
      // Lấy danh sách tên suppliers
      final supplierNames = suppliers.map((s) => s.name).toList();

      // Validation cho cột "Nhà cung cấp" (D) - từ row 2 đến 100
      for (int row = 2; row <= 100; row++) {
        final cell = sheet.getRangeByIndex(row, 4); // Column D
        cell.dataValidation.listOfValues = supplierNames;
      }
      print(
        '[ExcelTemplate] ✅ Đã thêm validation cho cột Nhà cung cấp (${supplierNames.length} items)',
      );
    }

    // Validation cho cột "Hiển thị (Active)" (G) - TRUE/FALSE
    for (int row = 2; row <= 100; row++) {
      final cell = sheet.getRangeByIndex(row, 7); // Column G
      cell.dataValidation.listOfValues = ['TRUE', 'FALSE'];
    }

    // Validation cho cột "Nổi bật (Featured)" (H) - TRUE/FALSE
    for (int row = 2; row <= 100; row++) {
      final cell = sheet.getRangeByIndex(row, 8); // Column H
      cell.dataValidation.listOfValues = ['TRUE', 'FALSE'];
    }

    // Validation cho cột "Là mặc định" (Q) - TRUE/FALSE
    for (int row = 2; row <= 100; row++) {
      final cell = sheet.getRangeByIndex(row, 17); // Column Q
      cell.dataValidation.listOfValues = ['TRUE', 'FALSE'];
    }

    print('[ExcelTemplate] ✅ Đã thêm data validation (dropdown)');
  }

  /// Thêm 4 dòng ví dụ
  void _addExampleRows(
    Worksheet sheet,
    List<CategoryModel> categories,
    List<SupplierModel> suppliers,
  ) {
    // Lấy tên danh mục và nhà cung cấp đầu tiên từ dữ liệu thực
    final String firstCategory = categories.isNotEmpty
        ? categories[0].name
        : '';
    final String secondCategory = categories.length > 1
        ? categories[1].name
        : firstCategory;
    final String firstSupplier = suppliers.isNotEmpty ? suppliers[0].name : '';
    final String secondSupplier = suppliers.length > 1
        ? suppliers[1].name
        : firstSupplier;

    // Dòng 1: SP-AO-01 - Áo Thun Nam - Size M (default)
    sheet.getRangeByIndex(2, 1).setText('SP-AO-01'); // A - Mã nhóm
    sheet.getRangeByIndex(2, 2).setText('Áo Thun Nam Basic'); // B - Tên SP
    sheet
        .getRangeByIndex(2, 3)
        .setText(firstCategory); // C - Danh mục (từ data thực)
    sheet
        .getRangeByIndex(2, 4)
        .setText(firstSupplier); // D - NCC (từ data thực)
    sheet
        .getRangeByIndex(2, 5)
        .setText('Áo thun nam chất cotton 100%, thoáng mát'); // E - Mô tả
    sheet.getRangeByIndex(2, 6).setText('ao-thun-nam-basic'); // F - Slug
    sheet.getRangeByIndex(2, 7).setText('TRUE'); // G - Hiển thị
    sheet.getRangeByIndex(2, 8).setText('FALSE'); // H - Nổi bật
    sheet
        .getRangeByIndex(2, 9)
        .setText('https://example.com/ao-thun.jpg'); // I - Ảnh chính
    sheet
        .getRangeByIndex(2, 10)
        .setText(
          'https://example.com/ao1.jpg,https://example.com/ao2.jpg',
        ); // J - Ảnh phụ
    sheet.getRangeByIndex(2, 11).setText('Size M'); // K - Tên biến thể
    sheet.getRangeByIndex(2, 12).setText('AO-M-001'); // L - SKU
    sheet.getRangeByIndex(2, 13).setNumber(100000); // M - Giá
    sheet.getRangeByIndex(2, 14).setNumber(0); // N - Giảm giá
    sheet.getRangeByIndex(2, 15).setNumber(50); // O - Tồn kho
    sheet.getRangeByIndex(2, 16).setText('Cái'); // P - Đơn vị
    sheet.getRangeByIndex(2, 17).setText('TRUE'); // Q - Mặc định

    // Dòng 2: SP-AO-01 - Size L
    sheet.getRangeByIndex(3, 1).setText('SP-AO-01');
    sheet.getRangeByIndex(3, 11).setText('Size L');
    sheet.getRangeByIndex(3, 12).setText('AO-L-001');
    sheet.getRangeByIndex(3, 13).setNumber(100000);
    sheet.getRangeByIndex(3, 14).setNumber(0);
    sheet.getRangeByIndex(3, 15).setNumber(40);
    sheet.getRangeByIndex(3, 16).setText('Cái');
    sheet.getRangeByIndex(3, 17).setText('FALSE');

    // Dòng 3: SP-AO-01 - Size XL (có giảm giá)
    sheet.getRangeByIndex(4, 1).setText('SP-AO-01');
    sheet.getRangeByIndex(4, 11).setText('Size XL');
    sheet.getRangeByIndex(4, 12).setText('AO-XL-001');
    sheet.getRangeByIndex(4, 13).setNumber(120000);
    sheet.getRangeByIndex(4, 14).setNumber(10);
    sheet.getRangeByIndex(4, 15).setNumber(10);
    sheet.getRangeByIndex(4, 16).setText('Cái');
    sheet.getRangeByIndex(4, 17).setText('FALSE');

    // Dòng 4: SP-TAO-01 - Táo Mỹ - Túi 1kg (default)
    sheet.getRangeByIndex(5, 1).setText('SP-TAO-01');
    sheet.getRangeByIndex(5, 2).setText('Táo Mỹ nhập khẩu');
    sheet
        .getRangeByIndex(5, 3)
        .setText(secondCategory); // C - Danh mục (từ data thực)
    sheet
        .getRangeByIndex(5, 4)
        .setText(secondSupplier); // D - NCC (từ data thực)
    sheet.getRangeByIndex(5, 5).setText('Táo Mỹ tươi ngon, giàu vitamin');
    sheet.getRangeByIndex(5, 6).setText('tao-my-nhap-khau');
    sheet.getRangeByIndex(5, 7).setText('TRUE');
    sheet.getRangeByIndex(5, 8).setText('TRUE');
    sheet.getRangeByIndex(5, 9).setText('https://example.com/tao.jpg');
    sheet.getRangeByIndex(5, 10).setText('https://example.com/tao1.jpg');
    sheet.getRangeByIndex(5, 11).setText('Túi 1kg');
    sheet.getRangeByIndex(5, 12).setText('TAO-1KG-001');
    sheet.getRangeByIndex(5, 13).setNumber(50000);
    sheet.getRangeByIndex(5, 14).setNumber(5);
    sheet.getRangeByIndex(5, 15).setNumber(100);
    sheet.getRangeByIndex(5, 16).setText('Túi');
    sheet.getRangeByIndex(5, 17).setText('TRUE');

    // Format các dòng ví dụ với màu nền nhạt
    for (int row = 2; row <= 5; row++) {
      for (int col = 1; col <= 17; col++) {
        final cell = sheet.getRangeByIndex(row, col);
        cell.cellStyle.backColor = '#FFF2CC'; // Màu vàng nhạt
        cell.cellStyle.borders.all.lineStyle = LineStyle.thin;
      }
    }

    // Thêm ghi chú cho người dùng
    sheet.getRangeByIndex(7, 1).setText('📝 Hướng dẫn nhập liệu:');
    sheet.getRangeByIndex(7, 1).cellStyle.bold = true;
    sheet.getRangeByIndex(7, 1).cellStyle.fontSize = 12;

    sheet
        .getRangeByIndex(8, 1)
        .setText(
          '• Các dòng 2-5 là VÍ DỤ - Bạn có thể XÓA và nhập dữ liệu thật',
        );
    sheet
        .getRangeByIndex(9, 1)
        .setText(
          '• Mã nhóm: Dùng để nhóm các biến thể của cùng 1 sản phẩm (VD: SP-AO-01)',
        );
    sheet
        .getRangeByIndex(10, 1)
        .setText(
          '• Chỉ điền Tên SP, Danh mục, NCC, Mô tả, Ảnh... ở DÒNG ĐẦU TIÊN của mỗi nhóm',
        );
    sheet
        .getRangeByIndex(11, 1)
        .setText(
          '• Các biến thể tiếp theo chỉ cần điền: Mã nhóm + thông tin biến thể (cột K-Q)',
        );
    sheet
        .getRangeByIndex(12, 1)
        .setText(
          '• Mỗi nhóm sản phẩm PHẢI có 1 biến thể mặc định (cột Q = TRUE)',
        );
    sheet
        .getRangeByIndex(13, 1)
        .setText(
          '• Danh mục và Nhà cung cấp: Chọn từ dropdown (hiển thị tiếng Việt)',
        );
    sheet
        .getRangeByIndex(14, 1)
        .setText(
          '• SKU (cột L) và Slug (cột F) có thể để trống - Hệ thống sẽ tự động tạo',
        );

    // Merge cells cho ghi chú
    for (int row = 8; row <= 14; row++) {
      sheet.getRangeByName('A$row:Q$row').merge();
      sheet.getRangeByIndex(row, 1).cellStyle.fontSize = 10;
      sheet.getRangeByIndex(row, 1).cellStyle.fontColor = '#0066CC';
    }

    print('[ExcelTemplate] ✅ Đã thêm 4 dòng ví dụ và ghi chú');
  }

  /// Auto-fit columns để hiển thị đẹp
  void _autoFitColumns(Worksheet sheet) {
    // Set độ rộng cột phù hợp
    sheet.getRangeByName('A1').columnWidth = 12; // A - Mã nhóm
    sheet.getRangeByName('B1').columnWidth = 25; // B - Tên sản phẩm
    sheet.getRangeByName('C1').columnWidth = 15; // C - Danh mục
    sheet.getRangeByName('D1').columnWidth = 18; // D - Nhà cung cấp
    sheet.getRangeByName('E1').columnWidth = 30; // E - Mô tả
    sheet.getRangeByName('F1').columnWidth = 20; // F - Slug
    sheet.getRangeByName('G1').columnWidth = 12; // G - Hiển thị
    sheet.getRangeByName('H1').columnWidth = 12; // H - Nổi bật
    sheet.getRangeByName('I1').columnWidth = 30; // I - Link ảnh chính
    sheet.getRangeByName('J1').columnWidth = 35; // J - Link ảnh phụ
    sheet.getRangeByName('K1').columnWidth = 15; // K - Tên biến thể
    sheet.getRangeByName('L1').columnWidth = 12; // L - SKU
    sheet.getRangeByName('M1').columnWidth = 12; // M - Giá gốc
    sheet.getRangeByName('N1').columnWidth = 12; // N - Giảm giá
    sheet.getRangeByName('O1').columnWidth = 10; // O - Tồn kho
    sheet.getRangeByName('P1').columnWidth = 12; // P - Đơn vị tính
    sheet.getRangeByName('Q1').columnWidth = 12; // Q - Là mặc định

    print('[ExcelTemplate] ✅ Đã auto-fit columns');
  }

  /// Lưu file và mở
  Future<void> _saveAndOpenFile(List<int> bytes) async {
    try {
      if (kIsWeb) {
        // Web: Tải xuống trực tiếp bằng conditional import
        print('[ExcelTemplate] 🌐 Web platform - downloading file...');

        downloadFileWeb(bytes, 'product_import_template.xlsx');

        print('[ExcelTemplate] ✅ File đã được tải xuống (Web)');
      } else {
        // Mobile/Desktop: Lưu vào thư mục Downloads
        final Directory directory = await getApplicationDocumentsDirectory();
        final String path = '${directory.path}/product_import_template.xlsx';
        final File file = File(path);

        print('[ExcelTemplate] 💾 Đang lưu file: $path');
        await file.writeAsBytes(bytes, flush: true);
        print('[ExcelTemplate] ✅ File đã được lưu: $path');

        // Mở file
        print('[ExcelTemplate] 📂 Đang mở file...');
        final result = await OpenFilex.open(path);
        print('[ExcelTemplate] Open result: ${result.message}');
      }
    } catch (e) {
      print('[ExcelTemplate] ❌ Lỗi khi lưu/mở file: $e');
      rethrow;
    }
  }
}
