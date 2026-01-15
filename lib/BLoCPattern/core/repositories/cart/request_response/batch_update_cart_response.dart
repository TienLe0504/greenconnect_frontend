/// 🔄 Response DTO for batch update cart items
///
/// Contains details about successful, failed, and deleted items
class BatchUpdateCartResponse {
  final ItemUpdateResult result;

  BatchUpdateCartResponse({required this.result});

  factory BatchUpdateCartResponse.fromJson(Map<String, dynamic> json) {
    return BatchUpdateCartResponse(
      result: ItemUpdateResult.fromJson(json['result'] as Map<String, dynamic>),
    );
  }

  @override
  String toString() => 'BatchUpdateCartResponse(result: $result)';
}

/// Detailed result of batch update operation
class ItemUpdateResult {
  final int successCount;
  final int failedCount;
  final int deletedCount;
  final List<FailedItemDetail> failedItems;

  ItemUpdateResult({
    required this.successCount,
    required this.failedCount,
    required this.deletedCount,
    required this.failedItems,
  });

  factory ItemUpdateResult.fromJson(Map<String, dynamic> json) {
    return ItemUpdateResult(
      successCount: json['successCount'] as int,
      failedCount: json['failedCount'] as int,
      deletedCount: json['deletedCount'] as int,
      failedItems:
          (json['failedItems'] as List<dynamic>?)
              ?.map(
                (item) =>
                    FailedItemDetail.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  @override
  String toString() =>
      'ItemUpdateResult(success: $successCount, failed: $failedCount, deleted: $deletedCount)';
}

/// Details of a failed item update
class FailedItemDetail {
  final String cartItemId;
  final String reason;
  final int? stockQuantity;

  FailedItemDetail({
    required this.cartItemId,
    required this.reason,
    this.stockQuantity,
  });

  factory FailedItemDetail.fromJson(Map<String, dynamic> json) {
    return FailedItemDetail(
      cartItemId: json['cartItemId'] as String,
      reason: json['reason'] as String,
      stockQuantity: json['stockQuantity'] as int?,
    );
  }

  @override
  String toString() =>
      'FailedItemDetail(id: $cartItemId, reason: $reason, stock: $stockQuantity)';
}
