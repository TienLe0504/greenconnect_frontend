import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';

abstract class SupportRequestState {}

class SupportRequestInitial extends SupportRequestState {}

class SupportRequestLoading extends SupportRequestState {}

class SupportRequestLoaded extends SupportRequestState {
  final List<OrderRequestModel> requests; // All requests cho current tab
  final int currentPage;
  final bool hasMoreData;
  final bool isFromCache;

  SupportRequestLoaded({
    required this.requests,
    required this.currentPage,
    this.hasMoreData = true,
    this.isFromCache = false,
  });
}

/// Loading more (pagination)
class SupportRequestLoadingMore extends SupportRequestState {
  final List<OrderRequestModel> currentRequests;

  SupportRequestLoadingMore(this.currentRequests);
}

class SupportRequestError extends SupportRequestState {
  final String message;

  SupportRequestError(this.message);
}
