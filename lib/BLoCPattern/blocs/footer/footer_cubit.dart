//  Footer Cubit - Quản lý state footer với SWR Pattern

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_model.dart';

class FooterCubit extends Cubit<FooterState> {
  final FooterRepository _repository;

  // Track deleted IDs để gửi lên bulk update
  final List<String> _deletedSectionIds = [];
  final List<String> _deletedLinkIds = [];

  // Getters
  List<String> get deletedSectionIds => List.unmodifiable(_deletedSectionIds);
  List<String> get deletedLinkIds => List.unmodifiable(_deletedLinkIds);

  FooterCubit({required FooterRepository repository})
    : _repository = repository,
      super(FooterInitial());

  // ============================================
  //  LOAD FOOTER WITH SWR PATTERN
  // ============================================

  /// Load footer data với SWR strategy
  ///
  /// Workflow:
  /// 1. Emit cache data ngay (FooterLoaded với isFromCache=true)
  /// 2. Fetch API in background
  /// 3. Emit fresh data (FooterLoaded với isFromCache=false)
  Future<void> loadFooter({bool includeInactive = false}) async {
    try {
      print('📋 [FooterCubit] loadFooter: includeInactive=$includeInactive');
      emit(FooterLoading());

      await _repository.getFooterWithCacheFirst(
        includeInactive: includeInactive,
        onDataReceived: ({required data, required isFromCache}) {
          print(
            '📋 [FooterCubit] onDataReceived: isFromCache=$isFromCache, sections=${data.sections.length}',
          );
          emit(FooterLoaded(footerData: data, isFromCache: isFromCache));
        },
      );
      print('📋 [FooterCubit] loadFooter completed');
    } catch (e) {
      print('📋 [FooterCubit] loadFooter error: $e');
      emit(FooterError(e.toString()));
    }
  }

  // ============================================
  //  TRACKING DELETED IDS
  // ============================================

  /// Track section ID đã xóa (để gửi bulk update)
  void trackDeletedSection(String sectionId) {
    if (!_deletedSectionIds.contains(sectionId)) {
      _deletedSectionIds.add(sectionId);
    }
  }

  /// Track link ID đã xóa (để gửi bulk update)
  void trackDeletedLink(String linkId) {
    if (!_deletedLinkIds.contains(linkId)) {
      _deletedLinkIds.add(linkId);
    }
  }

  /// Clear tracking sau khi save thành công
  void clearDeletedTracking() {
    _deletedSectionIds.clear();
    _deletedLinkIds.clear();
  }

  // ============================================
  //  BULK UPDATE - Lưu tất cả thay đổi
  // ============================================

  /// Bulk update - Lưu tất cả sections + links + deletes
  ///
  /// [sections]: List FooterSection từ UI (bao gồm new + updated)
  Future<void> bulkUpdate(List<dynamic> sections) async {
    try {
      emit(FooterBulkUpdateLoading());

      // Convert UI sections sang BulkSectionData
      final bulkSections = sections
          .map((s) => BulkSectionData.fromFooterSection(s))
          .toList();

      final request = FooterBulkUpdateRequest(
        sections: bulkSections,
        deletedSectionIds: _deletedSectionIds,
        deletedLinkIds: _deletedLinkIds,
      );

      final response = await _repository.bulkUpdate(request);

      // Clear tracking sau khi thành công
      clearDeletedTracking();

      emit(FooterBulkUpdateSuccess(response));

      // Reload footer sau khi update
      await loadFooter();
    } catch (e) {
      emit(FooterBulkUpdateError(e.toString()));
    }
  }

  // ============================================
  //  CACHE MANAGEMENT
  // ============================================

  /// Clear all footer cache (dùng khi cần force refresh)
  Future<void> clearCache() async {
    await _repository.clearFooterCache();
  }

  /// Clear cache for specific filter
  Future<void> clearCacheForFilter({bool activeOnly = false}) async {
    await _repository.clearFooterCache();
  }
}
