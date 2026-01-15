// Example BLoC Implementation for Settings Screen
// File: lib/manage/bloc/settings_bloc.dart (EXAMPLE - Tham khảo)

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

// ===== EVENTS =====

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Event để lưu RegionAddress
class SaveRegionAddressEvent extends SettingsEvent {
  final RegionAddress regionAddress;

  const SaveRegionAddressEvent(this.regionAddress);

  @override
  List<Object?> get props => [regionAddress];
}

/// Event để tải settings
class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

/// Event để xóa RegionAddress
class DeleteRegionAddressEvent extends SettingsEvent {
  final String addressId;

  const DeleteRegionAddressEvent(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

// ===== STATES =====

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

/// Loading state
class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

/// Success state - Settings loaded
class SettingsLoaded extends SettingsState {
  final List<Region> regions;
  final List<RegionAddress> regionAddresses;
  final List<ShippingTimeSlot> timeSlots;
  final List<FooterSection> footerSections;

  const SettingsLoaded({
    required this.regions,
    required this.regionAddresses,
    required this.timeSlots,
    required this.footerSections,
  });

  @override
  List<Object?> get props => [
    regions,
    regionAddresses,
    timeSlots,
    footerSections,
  ];
}

/// Success state - RegionAddress saved
class RegionAddressSaved extends SettingsState {
  final RegionAddress regionAddress;
  final String message;

  const RegionAddressSaved({
    required this.regionAddress,
    required this.message,
  });

  @override
  List<Object?> get props => [regionAddress, message];
}

/// Success state - RegionAddress deleted
class RegionAddressDeleted extends SettingsState {
  final String addressId;
  final String message;

  const RegionAddressDeleted({required this.addressId, required this.message});

  @override
  List<Object?> get props => [addressId, message];
}

/// Error state
class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

// ===== BLoC =====

/// BLoC để quản lý Settings
///
/// Sử dụng:
/// ```dart
/// context.read<SettingsBloc>().add(
///   SaveRegionAddressEvent(newRegionAddress),
/// );
/// ```
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  // TODO: Inject SettingsRepository
  // final SettingsRepository _repository;

  SettingsBloc(/* this._repository */) : super(const SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<SaveRegionAddressEvent>(_onSaveRegionAddress);
    on<DeleteRegionAddressEvent>(_onDeleteRegionAddress);
  }

  /// Handle LoadSettingsEvent
  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const SettingsLoading());

      // TODO: Implement - Load từ repository
      // final result = await _repository.getSettings();

      // Giả lập (demo)
      final regions = <Region>[];
      final regionAddresses = <RegionAddress>[];
      final timeSlots = <ShippingTimeSlot>[];
      final footerSections = <FooterSection>[];

      emit(
        SettingsLoaded(
          regions: regions,
          regionAddresses: regionAddresses,
          timeSlots: timeSlots,
          footerSections: footerSections,
        ),
      );
    } catch (e) {
      emit(SettingsError('Lỗi khi tải cài đặt: ${e.toString()}'));
    }
  }

  /// Handle SaveRegionAddressEvent
  ///
  /// Này là hàm được gọi từ _showRegionAddressDialog
  Future<void> _onSaveRegionAddress(
    SaveRegionAddressEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const SettingsLoading());

      final regionAddress = event.regionAddress;

      // TODO: Implement - Save to repository/database
      // await _repository.saveRegionAddress(regionAddress);

      // Giả lập (demo)
      print('[BLoC] Saving RegionAddress:');
      print('  - ID: ${regionAddress.id}');
      print('  - Region: ${regionAddress.regionId}');
      print('  - Type: ${regionAddress.addressType}');
      print('  - Full Address: ${regionAddress.fullAddress}');

      // Emit success state
      emit(
        RegionAddressSaved(
          regionAddress: regionAddress,
          message: 'Đã lưu địa chỉ thành công',
        ),
      );

      // Optional: Load lại settings sau khi lưu
      // Uncomment nếu muốn refresh UI
      // add(const LoadSettingsEvent());
    } catch (e) {
      emit(SettingsError('Lỗi khi lưu địa chỉ: ${e.toString()}'));
    }
  }

  /// Handle DeleteRegionAddressEvent
  Future<void> _onDeleteRegionAddress(
    DeleteRegionAddressEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const SettingsLoading());

      // TODO: Implement - Delete from repository
      // await _repository.deleteRegionAddress(event.addressId);

      // Giả lập (demo)
      print('[BLoC] Deleting RegionAddress: ${event.addressId}');

      emit(
        RegionAddressDeleted(
          addressId: event.addressId,
          message: 'Đã xóa địa chỉ thành công',
        ),
      );

      // Optional: Load lại settings
      // add(const LoadSettingsEvent());
    } catch (e) {
      emit(SettingsError('Lỗi khi xóa địa chỉ: ${e.toString()}'));
    }
  }
}
