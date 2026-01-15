//  Footer States - Qu?n l� tr?ng th�i footer v?i SWR Pattern

import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_model.dart';

/// Base abstract class cho t?t c? footer states
abstract class FooterState {}

/// Initial state - Chua load g�
class FooterInitial extends FooterState {}

/// Loading state - �ang load footer data
class FooterLoading extends FooterState {}

/// Loaded state - �� load xong footer data (SWR pattern)
///
/// isFromCache:
/// - true: Data t? cache (emit d?u ti�n)
/// - false: Data t? API (emit sau khi revalidate)
class FooterLoaded extends FooterState {
  final FooterResponseModel footerData;
  final bool isFromCache;

  FooterLoaded({required this.footerData, this.isFromCache = false});

  FooterLoaded copyWith({FooterResponseModel? footerData, bool? isFromCache}) {
    return FooterLoaded(
      footerData: footerData ?? this.footerData,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

/// Error state - C� l?i x?y ra
class FooterError extends FooterState {
  final String message;

  FooterError(this.message);
}

/// Bulk Update Loading - �ang luu t?t c? thay d?i
class FooterBulkUpdateLoading extends FooterState {}

/// Bulk Update Success - Luu t?t c? th�nh c�ng
class FooterBulkUpdateSuccess extends FooterState {
  final FooterBulkUpdateResponse response;

  FooterBulkUpdateSuccess(this.response);
}

/// Bulk Update Error - Luu t?t c? th?t b?i
class FooterBulkUpdateError extends FooterState {
  final String message;

  FooterBulkUpdateError(this.message);
}
