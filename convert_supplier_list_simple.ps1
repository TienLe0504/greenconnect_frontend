$file = "d:\Study\DACNTT\ProjectGreenConnect\green_connect - Copy\lib\manage\supplier\list_supplier.dart"
$content = Get-Content $file -Raw -Encoding UTF8

# Replace class names
$content = $content -replace 'CategoriesListScreen', 'SuppliersListScreen'
$content = $content -replace 'class _CategoriesListScreenState', 'class _SuppliersListScreenState'

# Replace imports
$content = $content -replace "package:green_connect/manage/category/category_cubit\.dart", "package:green_connect/manage/supplier/supplier_cubit.dart"
$content = $content -replace "package:green_connect/manage/category/category_state\.dart", "package:green_connect/manage/supplier/supplier_state.dart"
$content = $content -replace "package:green_connect/data/model/category_model\.dart", "package:green_connect/data/model/supplier_model.dart"

# Replace model types
$content = $content -replace 'CategoryModel', 'SupplierModel'
$content = $content -replace 'CategoriesCubit', 'SuppliersCubit'

# Replace state types (keep exact case)
$content = $content -replace 'CategoriesState', 'SuppliersState'
$content = $content -replace 'PaginatedCategoriesLoaded', 'PaginatedSuppliersLoaded'
$content = $content -replace 'CategoriesLoading', 'SuppliersLoading'
$content = $content -replace 'CategoriesError', 'SuppliersError'
$content = $content -replace 'CategoryOperationSuccess', 'SupplierOperationSuccess'

# Replace cubit methods
$content = $content -replace '\.loadCategoriesWithSWR\(', '.loadSuppliersWithSWR('
$content = $content -replace '\.searchCategoriesWithSWR\(', '.searchSuppliersWithSWR('
$content = $content -replace '\.toggleCategoryStatus\(', '.toggleSupplierStatus('

# Replace field names (Category uses imageUrl, Supplier uses logoUrl)
$content = $content -replace '\.imageUrl', '.logoUrl'

# Replace routes
$content = $content -replace '/manage/categories', '/manage/suppliers'

# Replace text labels
$content = $content -replace 'Danh sách danh mục', 'Danh sách nhà cung cấp'
$content = $content -replace 'Thêm danh mục', 'Thêm nhà cung cấp'
$content = $content -replace 'Sửa danh mục', 'Sửa nhà cung cấp'
$content = $content -replace 'danh mục', 'nhà cung cấp'

$content | Set-Content $file -Encoding UTF8 -NoNewline
Write-Host "Done converting list_supplier.dart - simple and correct!"
