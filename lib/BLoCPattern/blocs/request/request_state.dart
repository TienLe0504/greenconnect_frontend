import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_page_response.dart';

/// Base state cho Order Requests
abstract class OrderRequestState extends Equatable {
  const OrderRequestState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class OrderRequestInitial extends OrderRequestState {}

/// 🔄 Đang tạo request mới
class OrderRequestCreating extends OrderRequestState {}

/// ✅ Tạo request thành công
class OrderRequestCreated extends OrderRequestState {
  final OrderRequestModel request;

  const OrderRequestCreated(this.request);

  @override
  List<Object?> get props => [request];
}

/// 🔄 Đang cập nhật request (✅ Giữ data cũ để UI không bị trắng)
class OrderRequestUpdating extends OrderRequestState {
  final OrderRequestModel currentRequest;

  const OrderRequestUpdating(this.currentRequest);

  @override
  List<Object?> get props => [currentRequest];
}

/// ✅ Cập nhật request thành công
class OrderRequestUpdated extends OrderRequestState {
  final OrderRequestModel request;

  const OrderRequestUpdated(this.request);

  @override
  List<Object?> get props => [request];
}

/// 🔄 Đang tải request
class OrderRequestLoading extends OrderRequestState {}

/// ✅ Đã tải request thành công
class OrderRequestLoaded extends OrderRequestState {
  final OrderRequestModel request;
  final bool isFromCache;

  const OrderRequestLoaded({required this.request, this.isFromCache = false});

  @override
  List<Object?> get props => [request, isFromCache];
}

/// ❌ Lỗi thao tác
class OrderRequestError extends OrderRequestState {
  final String message;

  const OrderRequestError(this.message);

  @override
  List<Object?> get props => [message];
}

/// ✅ Thao tác thành công - UI nên reload data
class OrderRequestOperationSuccess extends OrderRequestState {
  const OrderRequestOperationSuccess();

  @override
  List<Object?> get props => [];
}

/// 🔄 Đang tải danh sách requests (page)
class OrderRequestsPageLoading extends OrderRequestState {}

/// ✅ Đã tải danh sách requests thành công
class OrderRequestsPageLoaded extends OrderRequestState {
  final OrderRequestPageResponse pageData;
  final bool isFromCache;

  const OrderRequestsPageLoaded({
    required this.pageData,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [pageData, isFromCache];
}
