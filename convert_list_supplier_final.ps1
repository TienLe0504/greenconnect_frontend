# Convert list_category.dart to list_supplier.dart
# This script replaces all category-related references with supplier equivalents

$filePath = "d:\Study\DACNTT\ProjectGreenConnect\green_connect - Copy\lib\manage\supplier\list_supplier.dart"

$content = Get-Content $filePath -Raw -Encoding UTF8

# Replace imports
$content = $content -replace "import 'package:green_connect/BLoCPattern/blocs/category/category_state\.dart';", "import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_state.dart';"
$content = $content -replace "import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit\.dart';", "import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';"
$content = $content -replace "import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss\.dart';", "import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';"

# Replace class names
$content = $content -replace "class CategoriesListScreen", "class SuppliersListScreen"
$content = $content -replace "class _CategoriesListScreenState", "class _SuppliersListScreenState"

# Replace State types
$content = $content -replace "CategoriesState", "SuppliersState"
$content = $content -replace "CategoriesCubit", "SuppliersCubit"

# Replace specific state classes
$content = $content -replace "CategoryOperationSuccess", "SupplierOperationSuccess"
$content = $content -replace "CategoryOperationError", "SupplierOperationError"
$content = $content -replace "CategoriesLoading", "SuppliersLoading"
$content = $content -replace "CategoriesLoaded", "SuppliersLoaded"
$content = $content -replace "CategoriesError", "SuppliersError"
$content = $content -replace "PaginatedCategoriesLoading", "PaginatedSuppliersLoading"
$content = $content -replace "PaginatedCategoriesLoaded", "PaginatedSuppliersLoaded"
$content = $content -replace "PaginatedCategoriesError", "PaginatedSuppliersError"

# Replace model types
$content = $content -replace "CategoryModel", "SupplierModel"
$content = $content -replace "List<CategoryModel>", "List<SupplierModel>"

# Replace variable names
$content = $content -replace "allCategories", "allSuppliers"
$content = $content -replace "filteredCategories", "filteredSuppliers"
$content = $content -replace "\bcategories\b", "suppliers"
$content = $content -replace "\bcategory\b", "supplier"

# Replace method names
$content = $content -replace "loadCategoriesWithSWR", "loadSuppliersWithSWR"
$content = $content -replace "searchCategoriesWithSWR", "searchSuppliersWithSWR"
$content = $content -replace "toggleCategoryStatus", "toggleSupplierStatus"
$content = $content -replace "_loadCategoriesFromCubit", "_loadSuppliersFromCubit"
$content = $content -replace "_buildCategoriesTable", "_buildSuppliersTable"

# Replace property names - IMPORTANT: supplier has different fields
$content = $content -replace "imageUrl", "logoUrl"
$content = $content -replace "displayOrder", "phoneNumber"
$content = $content -replace "lockedCategoryId", "lockedSupplierId"

# Replace text strings
$content = $content -replace "Quản lý Danh mục", "Quản lý Nhà cung cấp"
$content = $content -replace "Danh mục sản phẩm", "Nhà cung cấp"
$content = $content -replace "danh mục", "nhà cung cấp"
$content = $content -replace "Thêm danh mục", "Thêm nhà cung cấp"
$content = $content -replace "Sửa danh mục", "Sửa nhà cung cấp"
$content = $content -replace "Tên danh mục", "Tên nhà cung cấp"
$content = $content -replace "Ten danh muc", "Ten nha cung cap"
$content = $content -replace "Tìm kiếm theo tên danh mục", "Tìm kiếm theo tên nhà cung cấp"
$content = $content -replace "Thứ tự", "Số điện thoại"
$content = $content -replace "Thu tu", "So dien thoai"

# Replace routes
$content = $content -replace "'/manage/categories'", "'/manage/suppliers'"
$content = $content -replace "/manage/categories/", "/manage/suppliers/"

# Replace log messages
$content = $content -replace "\[ListCategory\]", "[ListSupplier]"

# Save the file
$content | Set-Content $filePath -Encoding UTF8 -NoNewline

Write-Host "✅ Conversion complete! list_supplier.dart is ready"
