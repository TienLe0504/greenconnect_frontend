# Script convert supplier_add.dart

$filePath = "d:\Study\DACNTT\ProjectGreenConnect\green_connect - Copy\lib\manage\supplier\supplier_add.dart"
$content = Get-Content $filePath -Raw

# Replace class names
$content = $content -replace 'CategoryAddScreen', 'SupplierAddScreen'
$content = $content -replace '_CategoryAddScreenState', '_SupplierAddScreenState'
$content = $content -replace 'category/cateory_cubit', 'supplier/supplier_cubit'
$content = $content -replace 'category/resquest_response/create_category', 'supplier/request_response/request_supplier'
$content = $content -replace 'CategoriesCubit', 'SuppliersCubit'
$content = $content -replace 'CreateCategoryRequest', 'CreateSupplierRequest'

# Replace form fields
$content = $content -replace '_displayOrderController', '_phoneController'
$content = $content -replace 'displayOrder', 'phoneNumber'
$content = $content -replace '_imageFile', '_logoFile'
$content = $content -replace 'imageUrl', 'logoUrl'

# Thêm fields mới
$content = $content -replace 'final _descriptionController = TextEditingController\(\);',
@'
final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
'@

# Replace text
$content = $content -replace 'danh mục', 'nhà cung cấp'
$content = $content -replace 'Danh mục', 'Nhà cung cấp'
$content = $content -replace 'category', 'supplier'
$content = $content -replace 'Category', 'Supplier'
$content = $content -replace 'categories', 'suppliers'
$content = $content -replace 'Categories', 'Suppliers'
$content = $content -replace '/admin/categories', '/admin/suppliers'
$content = $content -replace 'Hình ảnh', 'Logo'
$content = $content -replace 'Chọn ảnh', 'Chọn logo'

Set-Content $filePath $content -NoNewline
Write-Host "✅ Đã chuyển đổi supplier_add.dart!" -ForegroundColor Green
