# Script tự động chuyển đổi list_category.dart thành list_supplier.dart

$filePath = "d:\Study\DACNTT\ProjectGreenConnect\green_connect - Copy\lib\manage\supplier\list_supplier.dart"

# Đọc nội dung file
$content = Get-Content $filePath -Raw

# Replace tên class/import
$content = $content -replace 'CategoriesListScreen', 'SuppliersListScreen'
$content = $content -replace 'category/category_state', 'supplier/supplier_state'
$content = $content -replace 'category/cateory_cubit', 'supplier/supplier_cubit'
$content = $content -replace 'category/model/model_categoriesss', 'supplier/model/supplier_model'
$content = $content -replace 'CategoriesState', 'SuppliersState'
$content = $content -replace 'CategoriesCubit', 'SuppliersCubit'
$content = $content -replace 'CategoryModel', 'SupplierModel'
$content = $content -replace 'allCategories', 'allSuppliers'
$content = $content -replace 'filteredCategories', 'filteredSuppliers'

# Replace text hiển thị
$content = $content -replace 'Quản lý Danh mục', 'Quản lý Nhà cung cấp'
$content = $content -replace 'danh mục', 'nhà cung cấp'
$content = $content -replace 'Danh mục', 'Nhà cung cấp'
$content = $content -replace 'categories', 'suppliers'
$content = $content -replace 'category', 'supplier'
$content = $content -replace 'Categories', 'Suppliers'
$content = $content -replace 'Category', 'Supplier'

# Replace routes
$content = $content -replace '/admin/categories', '/admin/suppliers'

# Replace fields (logo thay vì image)
$content = $content -replace 'imageUrl', 'logoUrl'

# Ghi lại file
Set-Content $filePath $content -NoNewline

Write-Host "✅ Đã chuyển đổi list_supplier.dart thành công!" -ForegroundColor Green
