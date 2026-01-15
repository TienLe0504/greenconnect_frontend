import 'package:equatable/equatable.dart';
import '../models/voucher_model.dart';

abstract class VoucherState extends Equatable {
  const VoucherState();

  @override
  List<Object?> get props => [];
}

class VoucherInitial extends VoucherState {}

class VoucherLoading extends VoucherState {}

class VoucherLoaded extends VoucherState {
  final List<VoucherModel> availableVouchers;
  final List<VoucherModel> usedVouchers;
  final List<VoucherModel> expiredVouchers;
  final bool hasMoreAvailable;
  final bool hasMoreUsed;
  final bool hasMoreExpired;

  const VoucherLoaded({
    required this.availableVouchers,
    required this.usedVouchers,
    required this.expiredVouchers,
    this.hasMoreAvailable = true,
    this.hasMoreUsed = true,
    this.hasMoreExpired = true,
  });

  @override
  List<Object?> get props => [
    availableVouchers,
    usedVouchers,
    expiredVouchers,
    hasMoreAvailable,
    hasMoreUsed,
    hasMoreExpired,
  ];

  VoucherLoaded copyWith({
    List<VoucherModel>? availableVouchers,
    List<VoucherModel>? usedVouchers,
    List<VoucherModel>? expiredVouchers,
    bool? hasMoreAvailable,
    bool? hasMoreUsed,
    bool? hasMoreExpired,
  }) {
    return VoucherLoaded(
      availableVouchers: availableVouchers ?? this.availableVouchers,
      usedVouchers: usedVouchers ?? this.usedVouchers,
      expiredVouchers: expiredVouchers ?? this.expiredVouchers,
      hasMoreAvailable: hasMoreAvailable ?? this.hasMoreAvailable,
      hasMoreUsed: hasMoreUsed ?? this.hasMoreUsed,
      hasMoreExpired: hasMoreExpired ?? this.hasMoreExpired,
    );
  }
}

class VoucherLoadingMore extends VoucherState {
  final List<VoucherModel> availableVouchers;
  final List<VoucherModel> usedVouchers;
  final List<VoucherModel> expiredVouchers;
  final String tab;

  const VoucherLoadingMore({
    required this.availableVouchers,
    required this.usedVouchers,
    required this.expiredVouchers,
    required this.tab,
  });

  @override
  List<Object?> get props => [
    availableVouchers,
    usedVouchers,
    expiredVouchers,
    tab,
  ];
}

class VoucherError extends VoucherState {
  final String message;

  const VoucherError(this.message);

  @override
  List<Object?> get props => [message];
}
