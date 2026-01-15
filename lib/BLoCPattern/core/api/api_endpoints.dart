// 🔗 API Endpoints - Quản lý tất cả các endpoints của hệ thống
///
/// Cấu trúc: /api/{version}/{resource}
/// Ví dụ: /products
class ApiEndpoints {
  // 🏠 Base prefix
  //static const String _apiPrefix = '';

  // ============================================
  // 👤 USER MANAGEMENT ENDPOINTS
  // ============================================

  /// Users
  static const String users = '/users';
  static const String userById = '/users/{id}';
  static const String userProfile = '/users/profile';
  static const String userProfileByEmail =
      '/users/profile/email'; // GET /users/profile/email/{email}
  static const String userRoles = '/users/{id}/roles';
  static const String userBankInfo = '/users/{id}/bank-info';
  static const String updateUserProfile = '/users/profile/{userId}'; // PUT
  static const String userLoyaltyInfo =
      '/users/{userId}/loyalty-info'; // GET loyalty points & total payment

  // 👥 Staff Management (Admin only)
  static const String getNonCustomerUsers = '/admin/users/non-customers';
  static const String filterUsers = '/admin/users/filter';
  static const String updateUser = '/admin/users/email';
  static const String inviteUser = '/admin/users/invite';
  static const String resendActivation = '/admin/users/resend-activation';

  // 👥 Customer Management (Admin & Customer Support)
  static const String getCustomers = '/admin/users/customers';
  static const String filterCustomers = '/admin/users/customers/filter';

  // 🔧 User Status Update (Admin & Customer Support)
  static String updateUserStatus(String email) => '/admin/users/$email/status';

  // 🔐 Reset 2FA (Admin only)
  static String reset2FA(String email) => '/admin/users/$email/reset-2fa';

  // ============================================
  // 🔐 AUTHENTICATION & SECURITY ENDPOINTS
  // ============================================

  /// Authentication
  static const String login = '/auth/login';
  static const String loginCusotomer = '/users/login';
  static const String register = '/users/register'; // ✅ Customer registration
  static const String googleRegister =
      '/users/google-register'; // ✅ Google registration
  static const String googleLogin = '/users/google-login'; // ✅ Google login
  static const String loginWithGoogle = '/auth/google';
  static const String refreshToken = '/users/refresh';
  static const String logout =
      '/users/logout'; // ✅ Fixed: /users/logout (not /auth/logout)
  static const String logoutAll = '/users/logout-all'; // Logout all devices

  // ============================================
  // 🔐 ADMIN AUTHENTICATION WITH FA
  // ============================================

  /// Admin Login (FA với Google Authenticator)
  static const String adminLogin = '/admin/login';
  static const String adminGoogleLogin = '/admin/google-login';
  static const String adminVerifyOtp = '/admin/verify-otp';

  /// Admin Activate Account (FA)
  static const String adminActivateAccount = '/admin/manage/activate-account';
  static const String adminActivateGoogle = '/admin/manage/activate-google';

  /// OTP
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String resendOtp = '/auth/otp/resend';

  /// Password
  static const String forgotPassword = '/auth/password/forgot';
  static const String resetPassword = '/auth/password/reset';
  static const String changePassword = '/auth/password/change';

  /// 🔐 Forgot Password Flow (3 bước)
  /// Bước 1: Gửi OTP qua email
  static const String forgotPasswordSendOtp = '/forgot-password/send-otp';

  /// Bước 2: Xác thực OTP (kiểm tra OTP hợp lệ)
  static const String forgotPasswordVerifyOtp = '/forgot-password/verify-otp';

  /// Bước 3: Đặt lại mật khẩu (với OTP đã xác thực)
  static const String forgotPasswordResetPassword =
      '/forgot-password/reset-password';

  /// Device Management
  static const String registerDevice = '/devices/register';
  static const String unregisterDevice = '/devices/unregister';
  static const String getUserDevices = 'devices/user/{userId}';

  // ============================================
  // 📋 ORDER REQUEST ENDPOINTS
  // ============================================

  // ============================================
  // 📦 FOOTER ENDPOINTS
  // ============================================

  /// GET - Lấy toàn bộ footer (Public)
  static const String footerGetAll = '/footer/all';

  /// POST - Tạo section mới (Admin only)
  static const String footerCreateSection = '/footer/sections';

  /// PUT - Cập nhật section (Admin only)
  static String footerUpdateSection(String sectionId) =>
      '/footer/sections/$sectionId';

  /// DELETE - Xóa section (Admin only)
  static String footerDeleteSection(String sectionId) =>
      '/footer/sections/$sectionId';

  /// POST - Tạo link trong section (Admin only)
  static String footerCreateLink(String sectionId) =>
      '/footer/sections/$sectionId/links';

  /// PUT - Cập nhật link (Admin only)
  static String footerUpdateLink(String linkId) => '/footer/links/$linkId';

  /// DELETE - Xóa link (Admin only)
  static String footerDeleteLink(String linkId) => '/footer/links/$linkId';

  /// PUT - Bulk update (Lưu tất cả) (Admin only)
  static const String footerBulkUpdate = '/footer/bulk-update';

  // ============================================
  // ⚙️ SYSTEM CONFIGURATION ENDPOINTS
  // ============================================

  /// GET - Lấy Chatbot Prompt hiện tại (Admin only)
  static const String systemConfigGetChatbotPrompt =
      '/system-configurations/chatbot-prompt';

  /// PUT - Cập nhật/Tạo mới Chatbot Prompt (Admin only)
  static const String systemConfigUpdateChatbotPrompt =
      '/system-configurations/chatbot-prompt';

  // ============================================
  // 📦 PRODUCT ENDPOINTS
  // ============================================

  /// 🔍 Products - Public (Read-only)
  /// Endpoints để hiển thị sản phẩm trên frontend
  static const String products = '/products/admin/all/latest/page';
  static const String productByIdPublic = '/products/public/{productId}';
  static const String productDetail =
      '/products/{productId}'; // ✅ GET product detail by ID
  static const String productsByCategory = '/products/category/{categoryId}';
  static const String productsBySupplier = '/products/supplier/{supplierId}';
  static const String featuredProducts = '/products/featured';
  static const String bestSellingProducts = '/products/best-selling';
  static const String newProducts = '/products/new';

  /// 📝 Products - Admin CRUD Operations
  /// - POST   /products/create - Tạo sản phẩm mới
  /// - PUT    /products/update/{productId} - Cập nhật sản phẩm
  /// - GET    /products/{productId} - Lấy chi tiết sản phẩm (admin)
  /// - GET    /products/public/{productId} - Lấy chi tiết sản phẩm (public)
  /// - PUT    /products/rating/{productId} - Cập nhật rating/review
  /// - POST   /products/fix-main-image-urls - Fix main image URLs (batch)
  /// - POST   /products/updateflash - Cập nhật giá hàng loạt (batch discount)
  static const String productById = '/products/{productId}'; // GET (admin/ops)
  static const String productsCreate = '/products/create'; // POST
  static const String productsUpdate = '/products/update/{productId}'; // PUT
  static const String productsRating = '/products/rating/{productId}'; // PUT
  static const String productsFixMainImageUrls =
      '/products/fix-main-image-urls'; // POST
  static const String productsUpdateFlash =
      '/products/updateflash'; // POST - Batch update discount

  /// 🎨 Products - Variants & Images
  /// Quản lý biến thể (size, màu sắc) và hình ảnh sản phẩm
  static const String productVariants = '/products/{id}/variants';
  static const String productVariantById =
      '/products/{productId}/variants/{variantId}';
  static const String productImages = '/products/{id}/images';

  /// 📄 Products - Admin Pagination & Search
  /// Query params: page=0 (default), size=20 (default)
  /// - GET /products/admin/active/latest/page - Sản phẩm active
  /// - GET /products/admin/inactive/latest/page - Sản phẩm inactive
  /// - GET /products/admin/featured/latest/page - Sản phẩm nổi bật
  /// - GET /products/admin/all/latest/page - Tất cả sản phẩm
  /// - GET /products/search - Tìm kiếm sản phẩm (toàn text)
  static const String productsAdminActiveLatestPage =
      '/products/admin/active/latest/page'; // GET
  static const String productsAdminInactiveLatestPage =
      '/products/admin/inactive/latest/page'; // GET
  static const String productsAdminFeaturedLatestPage =
      '/products/admin/featured/latest/page'; // GET
  static const String productsAdminAllLatestPage =
      '/products/admin/all/latest/page'; // GET
  static const String productsSearch = '/products/search'; // GET

  /// 📤 Products - Import from Excel
  /// POST /products/import - Import sản phẩm từ file Excel
  static const String importProducts = '/products/import'; // POST

  /// 🎯 Products - Customer (Public - No Auth Required)
  /// Endpoints cho homepage sections
  static const String productsCustomerLatestPage =
      '/products/customer/latest/page'; // Sản phẩm mới nhất
  static const String productsCustomerBestSellingPage =
      '/products/customer/best-selling/page'; // Bán chạy
  static const String productsCustomerFlashSalePage =
      '/products/customer/flash-sale/page'; // Flash sale
  static const String productsCustomerFeaturedPage =
      '/products/customer/featured/page'; // Nổi bật
  static const String productsCustomerTopRatedWithReviewsPage =
      '/products/customer/top-rated-with-reviews/page'; // Đánh giá cao với reviews
  static const String productsCustomerFilter =
      '/products/customer/filter'; // 🔍 Lọc sản phẩm theo nhiều tiêu chí
  static const String productsPersonalRecommendations =
      '/products/recommendations/personal'; // 🎯 Gợi ý cá nhân hóa từ Recombee

  // ============================================
  // 📂 CATEGORY ENDPOINTS
  // ============================================

  /// Categories - Public
  static const String categories = '/categories';
  static const String categoryById = '/categories/{id}';
  static const String activeCategories = '/categories/active';
  static const String activeCategoriesPage = '/categories/active/latest/page';
  static const String categoriesCustomerActiveLatestPage =
      '/categories/customer/active/latest/page'; // 🎯 Sidebar categories (public)

  /// Categories - Admin
  static const String categoriesCreateAdmin = '/categories/create';
  static const String categoriesUpdateAdmin = '/categories/update/{categoryId}';
  static const String categoriesAdminAll = '/categories/admin/all';
  static const String categoriesAdminAllPage =
      '/categories/admin/all/latest/page';
  static const String categoriesAdminById = '/categories/admin/{categoryId}';
  static const String categoriesAdminInactive = '/categories/admin/inactive';
  static const String categoriesAdminInactivePage =
      '/categories/admin/inactive/latest/page';
  static const String categoriesSearch = '/categories/search';

  // ============================================
  // 🏪 SUPPLIER ENDPOINTS
  // ============================================

  /// Suppliers - Public
  static const String suppliers = '/suppliers';
  static const String supplierById = '/suppliers/{id}';
  static const String supplierMedia = '/suppliers/{id}/media';
  static const String supplierCertifications = '/suppliers/{id}/certifications';
  static const String activeSuppliers = '/suppliers/active';
  static const String suppliersActiveLatest = '/suppliers/active/latest';
  static const String suppliersActiveLatestPage =
      '/suppliers/active/latest/page';

  /// 🔓 PUBLIC Suppliers (không cần token)
  static const String suppliersPublicAllLatestPage =
      '/suppliers/public/all/latest/page';

  /// Suppliers - Admin
  static const String suppliersCreate = '/suppliers/create';
  static const String suppliersUpdate = '/suppliers/{id}/update';
  static const String suppliersToggleActive = '/suppliers/{id}/active';
  static const String suppliersAllLatest = '/suppliers/admin/all/latest';
  static const String suppliersAllLatestPage =
      '/suppliers/admin/all/latest/page';
  static const String suppliersInactiveLatest =
      '/suppliers/admin/inactive/latest';
  static const String suppliersInactiveLatestPage =
      '/suppliers/admin/inactive/latest/page';
  static const String suppliersSearch = '/suppliers/search';

  // ============================================
  // 🛒 CART ENDPOINTS (Customer Authentication Required)
  // ============================================

  /// Cart (khớp với CartController.java)
  static const String getCart = '/cart'; // GET - Lấy giỏ hàng
  static const String addToCart = '/cart/add'; // POST - Thêm vào giỏ
  static const String addOrUpdateCart =
      '/cart/add-or-update'; // POST - Thêm hoặc cập nhật (Smart Add)
  static const String updateCartItem =
      '/cart/update'; // PUT - Cập nhật số lượng
  static const String batchUpdateCartItems =
      '/cart/update-batch'; // PUT - Cập nhật nhiều items (batch)
  static const String removeCartItem =
      '/cart/item/{cartItemId}'; // DELETE - Xóa item
  static const String removeCartItemsBatch =
      '/cart/items/batch'; // DELETE - Xóa nhiều items
  static const String clearCart = '/cart/clear'; // DELETE - Xóa tất cả
  static const String getCartItemCount = '/cart/count'; // GET - Đếm số items
  static const String getTotalQuantity =
      '/cart/total-quantity'; // GET - Tổng quantity

  // ============================================
  // 📝 ORDER ENDPOINTS
  // ============================================

  /// Orders
  static const String orders = '/orders';
  static const String orderById = '/orders/{id}';
  static const String orderDetails = '/orders/{id}/details';
  static const String orderStatusHistory = '/orders/{id}/status-history';
  static const String myOrders = '/orders/my-orders';
  static const String createOrder = '/orders/create';
  static const String createCashOrder =
      '/orders/create-cash'; // POST - Create cash order
  static const String createVnpayOrder =
      '/orders/create-vnpay'; // POST - Create VNPay order
  static const String adminAllOrders =
      '/orders/admin/all'; // GET - Admin get all orders with filters
  static const String adminSearchOrders =
      '/orders/search'; // GET - Search orders with filters
  static const String vnpayCallback =
      '/orders/vnpay-callback'; // POST - VNPay IPN callback
  static String orderPaymentStatus(String orderId) =>
      '/orders/$orderId/payment-status'; // GET - Check payment status
  static String orderPaymentStatusByCode(String orderCode) =>
      '/orders/code/$orderCode/payment-status'; // GET - Check payment status by orderCode

  /// 🔄 Admin Update Order Status & Payment Status
  /// 📝 Admin Get Order Detail
  static String adminOrderDetail(String orderId) =>
      '/orders/admin/$orderId/detail'; // GET - Admin get order detail
  static String updateOrderStatusWithCashback(String orderId) =>
      '/orders/admin/$orderId/status-with-cashback'; // PUT - Update order status with cashback
  static String updateOrderPaymentStatus(String orderId) =>
      '/orders/admin/$orderId/payment-status'; // PUT - Update payment status
  static const String cancelOrder = '/orders/{id}/cancel';
  static const String confirmOrderReceived =
      '/orders/{id}/confirm-received'; // POST - User confirm received
  static const String updateOrderStatus = '/orders/{id}/status';

  /// 👤 Customer Orders
  static const String myOrdersFilter =
      '/orders/my-orders-filter'; // GET - Customer get orders with filters
  static const String myOrdersReview =
      '/orders/my-orders-review'; // GET - Customer get orders by review status (CHUA_DANH_GIA, DA_DANH_GIA)
  static String orderDetail(String orderId) =>
      '/orders/admin/$orderId/detail'; // GET - Customer/Admin get order detail (shared endpoint)

  /// Order Requests (Refund/Return/Complaint)
  static const String orderRequests = '/order-requests';
  static const String orderRequestById = '/order-requests/{id}';
  static const String createOrderRequest = '/order-requests/create';
  static const String myOrderRequests = '/order-requests/my-requests';
  static const String updateOrderRequest = '/order-requests/{id}/update';

  /// Get order requests by user ID with pagination and status filter
  /// GET /order-requests/user/{userId}?status={status}&page={page}&size={size}
  static String orderRequestsByUser(String userId) =>
      '/order-requests/user/$userId';

  /// Order Requests - Admin & Customer Support
  /// GET /order-requests/all?filter={filter}&page={page}&size={size}
  /// filter: all, DANG_XU_LY, HOAN_THANH (default: all)
  static const String orderRequestsAll = '/order-requests/all';

  /// Search Order Requests - Admin & Customer Support
  /// GET /order-requests/search?keyword={keyword}&filter={filter}&page={page}&size={size}
  /// Searches in: reason, email, phoneNumber, orderCode, requestId
  static const String orderRequestsSearch = '/order-requests/search';

  // ============================================
  // 💳 VOUCHER ENDPOINTS
  // ============================================

  /// Vouchers - Public
  static const String activeVouchers = '/vouchers/active';
  static const String vouchersAvailable = '/vouchers/available';
  static const String validateVoucherByCode =
      '/vouchers/validate/{voucherCode}';
  static const String userVouchers = '/vouchers/user-vouchers';
  static const String voucherByCode = '/vouchers/find-by-code/{voucherCode}';
  static const String vouchersWithUserUsage =
      '/vouchers/user/{userId}/with-usage'; // GET - Vouchers with usage status

  /// Vouchers - Admin
  static const String vouchersCreate = '/vouchers/create';
  static const String vouchersUpdate = '/vouchers/update/{voucherId}';
  static const String voucherById = '/vouchers/{voucherId}';
  static const String vouchersAdminList = '/vouchers/admin/list';
  static const String vouchersToggleStatus =
      '/vouchers/toggle-status/{voucherId}';
  static const String vouchersDelete = '/vouchers/{voucherId}';
  static const String vouchersAdminActiveLatestPage =
      '/vouchers/admin/active/latest/page';
  static const String vouchersAdminInactiveLatestPage =
      '/vouchers/admin/inactive/latest/page';
  static const String vouchersAdminAllLatestPage =
      '/vouchers/admin/all/latest/page';
  static const String vouchersSearch = '/vouchers/search';

  // ============================================
  // ⭐ REVIEW ENDPOINTS
  // ============================================

  /// Reviews
  static const String reviews = '/reviews';
  static const String reviewById = '/reviews/{id}';
  static const String productReviews = '/products/{productId}/reviews';
  static const String myReviews = '/reviews/my-reviews';
  static const String createReview = '/reviews/create';
  static const String updateReview = '/reviews/{id}/update';
  static const String deleteReview = '/reviews/{id}/delete';
  static const String shopReplyReview = '/reviews/{id}/reply';

  /// 🔍 Admin Review Search & Filter
  static const String adminSearchReviews = '/reviews/admin/search';

  // ============================================
  // 🎁 PROMOTION CAMPAIGNS ENDPOINTS
  // ============================================

  /// 📝 Promotion Campaigns - Admin CRUD Operations
  /// - POST   /promotion-campaigns/create - Tạo campaign mới
  /// - GET    /promotion-campaigns/get/{campaignId} - Lấy chi tiết campaign
  /// - PUT    /promotion-campaigns/update/{campaignId} - Cập nhật campaign
  static const String promotionCampaignsCreate =
      '/promotion-campaigns/create'; // POST
  static const String promotionCampaignById =
      '/promotion-campaigns/get/{campaignId}'; // GET
  static const String promotionCampaignsUpdate =
      '/promotion-campaigns/update/{campaignId}'; // PUT

  /// 🛍️ Promotion Campaigns - Product Management
  /// - POST   /promotion-campaigns/add/{campaignId}/products - Thêm một sản phẩm vào campaign
  /// - POST   /promotion-campaigns/add/{campaignId}/products/batch - Thêm nhiều sản phẩm (batch)
  /// - DELETE /promotion-campaigns/remove/{campaignId}/products/{productId} - Xóa một sản phẩm
  /// - DELETE /promotion-campaigns/remove/{campaignId}/products/batch - Xóa nhiều sản phẩm (batch)
  /// - DELETE /promotion-campaigns/removeall/{campaignId}/products - Xóa tất cả sản phẩm
  /// - GET    /promotion-campaigns/{campaignId}/products/page - Lấy danh sách sản phẩm có sẵn (từ catalog)
  ///   Query params: categoryId (optional), page=0 (default), size=20 (default)
  ///   Response: List<ProductInCampaignResponse> - mỗi item có cờ isInCampaign để phân biệt sản phẩm đã thêm hay chưa
  static const String promotionCampaignsAddProducts =
      '/promotion-campaigns/add/{campaignId}/products'; // POST
  static const String promotionCampaignsAddProductsBatch =
      '/promotion-campaigns/add/{campaignId}/products/batch'; // POST
  static const String promotionCampaignsRemoveProduct =
      '/promotion-campaigns/remove/{campaignId}/products/{productId}'; // DELETE
  static const String promotionCampaignsRemoveProductsBatch =
      '/promotion-campaigns/remove/{campaignId}/products/batch'; // DELETE
  static const String promotionCampaignsRemoveAllProducts =
      '/promotion-campaigns/removeall/{campaignId}/products'; // DELETE
  static const String promotionCampaignsProductsPage =
      '/promotion-campaigns/{campaignId}/products/page'; // GET

  /// 💰 Promotion Campaigns - Discount Operations
  /// - POST /promotion-campaigns/apply-discount/{campaignId} - Áp dụng discount cho campaign
  /// - POST /promotion-campaigns/remove-discount/{campaignId} - Gỡ bỏ discount
  static const String promotionCampaignsApplyDiscount =
      '/promotion-campaigns/apply-discount/{campaignId}'; // POST
  static const String promotionCampaignsRemoveDiscount =
      '/promotion-campaigns/remove-discount/{campaignId}'; // POST

  /// 📄 Promotion Campaigns - Get Latest (Non-paginated)
  /// - GET /promotion-campaigns/active/latest - Campaign đang active (limit 10)
  /// - GET /promotion-campaigns/admin/inactive/latest - Campaign inactive (limit 10)
  /// - GET /promotion-campaigns/admin/all/latest - Tất cả campaign (limit 10)
  /// - GET /promotion-campaigns/admin/ongoing/latest - Campaign còn hiệu lực (limit 10)
  /// - GET /promotion-campaigns/admin/expired/latest - Campaign đã hết hạn (limit 10)
  static const String promotionCampaignsActiveLatest =
      '/promotion-campaigns/active/latest'; // GET
  static const String promotionCampaignsAdminInactiveLatest =
      '/promotion-campaigns/admin/inactive/latest'; // GET
  static const String promotionCampaignsAdminAllLatest =
      '/promotion-campaigns/admin/all/latest'; // GET
  static const String promotionCampaignsAdminValidLatest =
      '/promotion-campaigns/admin/valid/latest'; // GET
  static const String promotionCampaignsAdminExpiredLatest =
      '/promotion-campaigns/admin/expired/latest'; // GET

  static const String promotionProductInCampain =
      '/promotion-campaigns/{campaignId}/products/page';

  static const String promotionAllProductForAddCampain =
      '/promotion-campaigns/products/all/page'; // cach dung: GET /promotion-campaigns/products/all/page?page={page}&size={size}

  static const String promotionProductByCategoryForAddCampain =
      '/promotion-campaigns/products/all/page'; // cach dung: GET /promotion-campaigns/products/all/page?categoryId={categoryId}&page={page}&size={size}
  // GET
  //       @GetMapping("/{campaignId}/products/page")
  // @PreAuthorize("hasRole('ADMIN') or hasRole('MARKETING_MANAGER')")
  // public ResponseEntity<ApiResponse<Page<com.greenconnect.greenconnect_api.dtos.response.ProductInCampaignResponse>>> getProductsForCampaign(
  //         @PathVariable UUID campaignId,
  //         @RequestParam(required = false) UUID categoryId,
  //         @RequestParam(defaultValue = "0") int page,
  // @RequestParam(defaultValue = "20") int size) {
  /// 📄 Promotion Campaigns - Admin Pagination & Search
  /// Query params: page=0 (default), size=20 (default)
  /// - GET /promotion-campaigns/active/latest/page?page={page}&size={size} - Campaign đang active
  /// - GET /promotion-campaigns/admin/inactive/latest/page?page={page}&size={size} - Campaign inactive
  /// - GET /promotion-campaigns/admin/all/latest/page?page={page}&size={size} - Tất cả campaign
  /// - GET /promotion-campaigns/admin/valid/latest/page?page={page}&size={size} - Campaign còn hiệu lực
  /// - GET /promotion-campaigns/admin/expired/latest/page?page={page}&size={size} - Campaign đã hết hạn
  /// - GET /promotion-campaigns/search?keyword={keyword}&page={page}&size={size} - Tìm kiếm campaign
  static const String promotionCampaignsActiveLatestPage =
      '/promotion-campaigns/active/latest/page'; // GET
  static const String promotionCampaignsAdminInactiveLatestPage =
      '/promotion-campaigns/admin/inactive/latest/page'; // GET
  static const String promotionCampaignsAdminAllLatestPage =
      '/promotion-campaigns/admin/all/latest/page'; // GET
  static const String promotionCampaignsAdminValidLatestPage =
      '/promotion-campaigns/admin/valid/latest/page'; // GET
  static const String promotionCampaignsCustomerValidLatestPage =
      '/promotion-campaigns/customer/valid/latest/page';
  static const String promotionCampaignsCustomerBulkPurchaseLatest =
      '/promotion-campaigns/customer/bulk-purchase/latest'; // GET - Lấy campaign ưu đãi mua nhiều
  static const String promotionCampaignsAdminExpiredLatestPage =
      '/promotion-campaigns/admin/expired/latest/page'; // GET
  static const String promotionCampaignsSearch =
      '/promotion-campaigns/search'; // GET (keyword, page, size)

  /// 🔧 Promotion Campaigns - Admin Operations
  /// - GET /promotion-campaigns/get/{campaignId} - Lấy chi tiết campaign
  /// - DELETE /promotion-campaigns/delete/{campaignId} - Xóa campaign
  /// - PATCH /promotion-campaigns/admin/toggle-active/{campaignId}?isActive={true/false} - Toggle active status
  static const String promotionCampaignsById =
      '/promotion-campaigns/get/{id}'; // GET
  static const String promotionCampaignsDelete =
      '/promotion-campaigns/delete/{id}'; // DELETE

  // Note: Backend không có toggle-active endpoint riêng
  // Dùng promotionCampaignsUpdate với body { "isActive": true/false }

  // ============================================
  // 📍 ADDRESS ENDPOINTS
  // ============================================

  /// Addresses (Old endpoints - Deprecated)
  static const String addresses = '/addresses';
  static const String addressById = '/addresses/{id}';
  static const String myAddresses = '/addresses/my-addresses';
  static const String defaultAddress = '/addresses/default';
  static const String setDefaultAddress = '/addresses/{id}/set-default';

  /// ✅ NEW Address endpoints (User management integrated)
  /// GET /users/{userId}/addresses - Lấy danh sách địa chỉ của user
  static const String getUserAddresses = '/users/{userId}/addresses';

  /// POST /users/addresses - Thêm địa chỉ mới
  static const String createAddress = '/users/addresses';

  /// PUT /users/addresses/{addressId} - Cập nhật địa chỉ
  static const String updateAddress = '/users/addresses/{addressId}';

  /// DELETE /users/addresses/{addressId} - Xóa địa chỉ
  static const String deleteAddress = '/users/addresses/{addressId}';

  // ============================================
  // 💖 FAVORITE MANAGEMENT ENDPOINTS
  // ============================================

  /// POST /users/{userId}/favorites/{productId} - Thêm sản phẩm vào yêu thích
  static const String addFavorite = '/users/{userId}/favorites/{productId}';

  /// DELETE /users/{userId}/favorites/{productId} - Xóa sản phẩm khỏi yêu thích
  static const String removeFavorite = '/users/{userId}/favorites/{productId}';

  /// GET /users/{userId}/favorites - Lấy danh sách sản phẩm yêu thích (có phân trang)
  static const String getFavoriteProducts = '/users/{userId}/favorites';

  /// GET /users/products/{productId} - Lấy product với trạng thái favorite (userId từ Authorization header)
  static const String getProductWithFavoriteStatus =
      '/users/products/{productId}';

  // ============================================
  // 🌍 REGION & DELIVERY ENDPOINTS
  // ============================================

  /// Regions
  static const String regions = '/regions';
  static const String regionById = '/regions/{id}';
  static const String regionAddresses = '/regions/{id}/addresses';
  static const String activeRegions = '/regions/active';

  /// Delivery
  static const String shippingTimeSlots = '/shipping/time-slots';
  static const String calculateShippingFee = '/shipping/calculate-fee';

  // ============================================
  // 🔔 NOTIFICATION ENDPOINTS
  // ============================================

  /// Notifications
  static const String notifications = '/notifications';
  static const String notificationById = '/notifications/{id}';
  static const String myNotifications = '/notifications/my-notifications';
  static const String markAsRead = '/notifications/{id}/read';
  static const String markAllAsRead = '/notifications/read-all';
  static const String unreadCount = '/notifications/unread-count';
  static const String deleteNotification = '/notifications/{id}/delete';

  /// Manager Notifications (Admin/Customer Support)
  /// GET /notifications/manager?filter={filter}&page={page}&size={size}
  /// filter: all, today, this_week, this_month, 6_month, 1_year
  static const String notificationsManager = '/notifications/manager';

  /// Mark multiple notifications as read
  /// PUT /notifications/read-multiple
  /// Body: List of notification IDs
  static const String notificationsReadMultiple =
      '/notifications/read-multiple';

  /// Search manager notifications
  /// GET /notifications/manager/search?keyword={keyword}&filter={filter}&page={page}&size={size}
  /// filter: all, today, this_week, this_month, 6_month, 1_year
  static const String notificationsManagerSearch =
      '/notifications/manager/search';

  /// Get recent manager notifications (for popup)
  /// GET /notifications/manager/recent
  /// Returns: 6 most recent notifications (unread first, then read)
  static const String notificationsManagerRecent =
      '/notifications/manager/recent';

  /// Customer Notifications (Paginated)
  /// GET /notifications/customer?page={page}&size={size}
  static const String notificationsCustomer = '/notifications/customer';

  /// Get recent customer notifications (for popup)
  /// GET /notifications/customer/recent
  /// Returns: 6 most recent notifications for customer
  static const String notificationsCustomerRecent =
      '/notifications/customer/recent';

  // ============================================
  // 💬 CONVERSATION & MESSAGE ENDPOINTS
  // ============================================

  /// Conversations
  static const String conversations = '/conversations';
  static const String conversationById = '/conversations/{id}';
  static const String myConversations = '/conversations/my-conversations';
  static const String createConversation = '/conversations/create';

  /// Messages
  static const String conversationMessages = '/conversations/{id}/messages';
  static const String sendMessage = '/conversations/{id}/messages/send';
  static const String markMessagesAsRead = '/conversations/{id}/messages/read';

  // ============================================
  // 🏠 HOMEPAGE & BANNER ENDPOINTS
  // ============================================

  /// Banners
  static const String banners = '/banners';
  static const String bannerById = '/banners/{id}';
  static const String bannerGroups = '/banners/groups';
  static const String bannerGroupById = '/banners/groups/{id}';
  static const String activeBanners = '/banners/active';

  /// Homepage
  static const String homepageLayouts = '/homepage/layouts';
  static const String homepageData = '/homepage/data';

  // ============================================
  // 📊 FOOTER ENDPOINTS
  // ============================================

  /// Footer
  static const String footerSections = '/footer/sections';
  static const String footerLinks = '/footer/links';

  // ============================================
  // 📱 MEDIA UPLOAD ENDPOINTS
  // ============================================

  /// Media Upload (Internal server)
  static const String uploadImage = '/media/upload/image';
  static const String uploadVideo = '/media/upload/video';
  static const String uploadMultiple = '/media/upload/multiple';

  // ============================================
  // 💬 CHAT/CONVERSATION ENDPOINTS
  // ============================================

  /// Conversations - Grouped endpoints
  static const conversationsEndpoints = _ConversationEndpoints();

  // ============================================
  // � HELPER METHODS
  // ============================================

  /// Replace path parameters trong endpoint
  ///
  /// Ví dụ:
  /// ```dart
  /// final endpoint = ApiEndpoints.replaceParams(
  ///   ApiEndpoints.productById,
  /// );
  /// // Result: /products/13-abc
  /// ```
  static String replaceParams(String endpoint, Map<String, String> params) {
    String result = endpoint;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }

  // ============================================
  // 🛠️ UTILITY METHODS
  // ============================================

  /// Build query string từ Map parameters
  ///
  /// Ví dụ:
  /// ```dart
  /// final queryString = ApiEndpoints.buildQueryString({
  ///   'page': '1',
  ///   'limit': '20',
  ///   'category': 'fruits'
  /// });
  /// // Result: ?page=1&limit=20&category=fruits
  /// ```
  static String buildQueryString(Map<String, dynamic> params) {
    if (params.isEmpty) return '';

    final queryParts = params.entries
        .where((entry) => entry.value != null)
        .map(
          (entry) =>
              '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
        )
        .toList();

    return queryParts.isEmpty ? '' : '?${queryParts.join('&')}';
  }
}

/// 💬 Conversation Endpoints - Grouped for better organization
class _ConversationEndpoints {
  const _ConversationEndpoints();

  /// Base path
  String get base => '/conversations';

  /// POST /conversations/start - Khách hàng bắt đầu cuộc trò chuyện mới
  String get startConversation => '/conversations/start';

  /// GET /conversations/active - Lấy conversation đang active của customer hiện tại
  String get active => '/conversations/active';

  /// GET /conversations/user/{email} - Lấy conversation của user theo email
  String userConversation(String email) => '/conversations/user/$email';

  /// GET /conversations/{conversationId}/messages - Lấy messages của conversation
  String messagesOf(String conversationId) =>
      '/conversations/$conversationId/messages';

  /// GET /conversations/getAll - Lấy tất cả conversations (Admin/Support)
  String get getAll => '/conversations/getAll';

  /// GET /conversations/status/{status} - Lấy conversations theo status (Admin/Support)
  String byStatus(String status) => '/conversations/status/$status';

  /// GET /conversations/my - Lấy conversations của customer hiện tại
  String get my => '/conversations/my';

  /// GET /conversations/assigned - Lấy conversations được assign cho agent
  String get assigned => '/conversations/assigned';

  /// POST /conversations/{conversationId}/mark-read - Đánh dấu conversation đã đọc
  String markRead(String conversationId) =>
      '/conversations/$conversationId/mark-read';

  /// POST /conversations/messages/{messageId}/mark-read - Đánh dấu tin nhắn đã đọc
  String markMessageRead(String messageId) =>
      '/conversations/messages/$messageId/mark-read';

  /// GET /conversations/{conversationId}/unread-count - Đếm tin nhắn chưa đọc
  String unreadCount(String conversationId) =>
      '/conversations/$conversationId/unread-count';

  /// WebSocket endpoint
  String get ws => '/ws';

  /// STOMP destinations
  String conversationTopic(String conversationId) =>
      '/topic/conversations/$conversationId';
  String get supportNotifications => '/topic/support/notifications';
  String get userAcks => '/user/queue/acks';
  String get userErrors => '/user/queue/errors';

  /// STOMP send destinations
  String sendMessage(String conversationId) => '/app/chat.send/$conversationId';
  String markReadWebSocket(String conversationId) =>
      '/app/chat.markRead/$conversationId';
}

// ============================================
// 📊 DASHBOARD ENDPOINTS
// ============================================
extension DashboardEndpoints on ApiEndpoints {
  /// Base path
  static const String _dashboardBase = '/dashboard';

  /// GET /dashboard/comparison-stats - Thống kê so sánh tuần này vs tuần trước
  static const String comparisonStats = '$_dashboardBase/comparison-stats';

  /// GET /dashboard/revenue-chart?days=30 - Biểu đồ doanh thu theo ngày
  static const String revenueChart = '$_dashboardBase/revenue-chart';

  /// GET /dashboard/top-products?limit=5 - Top sản phẩm bán chạy
  static const String topProducts = '$_dashboardBase/top-products';

  /// GET /dashboard/order-status-chart - Phân bố trạng thái đơn hàng
  static const String orderStatusChart = '$_dashboardBase/order-status-chart';

  /// GET /dashboard/top-categories?limit=5 - Top danh mục bán chạy
  static const String topCategories = '$_dashboardBase/top-categories';

  /// GET /dashboard/top-suppliers?limit=5 - Top nhà cung cấp
  static const String topSuppliers = '$_dashboardBase/top-suppliers';
}

// Static accessor cho các endpoint dashboard
class DashboardApi {
  static const String comparisonStats = '/api/dashboard/comparison-stats';
  static const String revenueChart = '/api/dashboard/revenue-chart';
  static const String topProducts = '/api/dashboard/top-products';
  static const String orderStatusChart = '/api/dashboard/order-status-chart';
  static const String topCategories = '/api/dashboard/top-categories';
  static const String topSuppliers = '/api/dashboard/top-suppliers';
}

// ============================================
// 🤖 AI CHAT ENDPOINTS
// ============================================
class AiChatEndpoints {
  /// POST - Gửi tin nhắn và nhận response từ AI bot
  /// Request: { "userQuery": "..." } (CHỈ 1 FIELD!)
  /// Response: { code, message, result: { sessionId, botMessage, products[] } }
  static const String ask = '/api/chat/ask';

  /// GET - Load lịch sử chat (phân trang)
  /// Query params: page (0-based), size (default 20)
  /// Response: { code, message, result: { sessionId, sessionTitle, messages[], currentPage, totalPages } }
  static const String history = '/api/chat/history';
}
