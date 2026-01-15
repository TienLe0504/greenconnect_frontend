import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/footer/footer_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late List<FooterSection> _footerSections;
  bool _isFirstLoad = true; // Track xem có phải lần đầu load không

  @override
  void initState() {
    super.initState();
    _footerSections = [];
    // ✅ Delay để context sẵn sàng rồi mới load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFooterData();
    });
  }

  /// Load footer data từ API với SWR pattern
  void _loadFooterData() {
    // Lấy FooterCubit từ context (đã provide trong BlocProviders)
    context.read<FooterCubit>().loadFooter(includeInactive: true);
  }

  void _onDataChanged() {
    setState(() {});
  }

  void _onSaveAll() async {
    try {
      // Call bulk update với sections hiện tại + deleted IDs
      await context.read<FooterCubit>().bulkUpdate(_footerSections);
    } catch (e) {
      // Error sẽ được handle trong BlocListener
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Cài đặt Cửa hàng',
      currentRoute: '/manage/settings',
      child: BlocConsumer<FooterCubit, FooterState>(
        listener: (context, state) {
          if (state is FooterLoaded) {
            // ✅ SWR Pattern: Update UI với data (cache hoặc API)
            setState(() {
              _footerSections = state.footerData.toFooterSections();
              if (_isFirstLoad && !state.isFromCache) {
                _isFirstLoad = false; // Đã load xong lần đầu từ API
              }
            });
          } else if (state is FooterBulkUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Đã lưu thành công! Tạo: ${state.response.sectionsCreated} sections, '
                  '${state.response.linksCreated} links. '
                  'Xóa: ${state.response.sectionsDeleted} sections, '
                  '${state.response.linksDeleted} links.',
                ),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is FooterBulkUpdateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is FooterError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi tải footer: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          // ✅ SWR Pattern: Show skeleton ONLY khi:
          // 1. Lần đầu load (isFirstLoad = true)
          // 2. Chưa có cache (state is FooterLoading)
          // 3. Hoặc đang load và chưa có data
          final shouldShowSkeleton =
              _isFirstLoad &&
              (state is FooterLoading ||
                  (state is FooterLoaded &&
                      state.isFromCache &&
                      _footerSections.isEmpty));

          if (shouldShowSkeleton) {
            return _buildSkeletonLoading();
          }

          // Show loading overlay khi bulk update
          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildFooterSettings(),
                  ],
                ),
              ),
              if (state is FooterBulkUpdateLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cài đặt Footer',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AdminColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Quản lý thông tin hiển thị ở chân trang website',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: AdminColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFooterSettings() {
    return Column(
      children: [
        // Save All button at top
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: _onSaveAll,
            icon: const Icon(Icons.save, size: 16),
            label: Text(
              'Lưu tất cả thay đổi',
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),

        _buildCard(
          title: 'Cài đặt Chân trang (Footer)',
          child: Column(
            children: [
              ..._footerSections.map(
                (section) => _buildFooterSectionEntry(section),
              ),
              const SizedBox(height: 12),
              Center(
                child: SizedBox(
                  width: 180,
                  child: OutlinedButton.icon(
                    onPressed: () => _showSectionDialog(),
                    icon: const Icon(Icons.add, size: 14),
                    label: Text(
                      'Thêm nhóm Footer mới',
                      style: GoogleFonts.montserrat(fontSize: 11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterSectionEntry(FooterSection section) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AdminColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                section.name,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AdminColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Thứ tự: ${section.sortOrder}',
                  style: GoogleFonts.montserrat(
                    fontSize: 10,
                    color: AdminColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              // Edit button
              SizedBox(
                width: 36,
                child: IconButton(
                  icon: const Icon(
                    Icons.edit,
                    size: 16,
                    color: AdminColors.primary,
                  ),
                  onPressed: () => _showSectionDialog(section),
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                ),
              ),
              // Delete button
              SizedBox(
                width: 36,
                child: IconButton(
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  onPressed: () => _deleteSection(section),
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const Divider(),
          ...section.links.map(
            (link) => ListTile(
              title: Text(
                link.iconKey.label,
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              subtitle: Text(
                link.value,
                style: GoogleFonts.montserrat(fontSize: 10),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit,
                      size: 14,
                      color: AdminColors.primary,
                    ),
                    onPressed: () => _showLinkDialog(section, link),
                    splashRadius: 16,
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 14, color: Colors.red),
                    onPressed: () => _deleteLink(section, link),
                    splashRadius: 16,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              dense: true,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _showLinkDialog(section),
            icon: const Icon(Icons.add_link, size: 14),
            label: Text(
              'Thêm nội dung mới',
              style: GoogleFonts.montserrat(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  /// Dialog thêm/sửa Footer Section
  Future<void> _showSectionDialog([FooterSection? sectionToEdit]) async {
    final nameController = TextEditingController(
      text: sectionToEdit?.name ?? '',
    );
    final sortOrderController = TextEditingController(
      text: sectionToEdit?.sortOrder.toString() ?? '1',
    );

    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          sectionToEdit == null ? 'Thêm nhóm Footer mới' : 'Sửa nhóm Footer',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Tên nhóm',
                hintText: 'vd: Công ty, Cần giúp đỡ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: sortOrderController,
              decoration: InputDecoration(
                labelText: 'Thứ tự hiển thị',
                hintText: 'vd: 1, 2, 3...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: GoogleFonts.montserrat()),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final sortOrderStr = sortOrderController.text.trim();

              if (name.isEmpty || sortOrderStr.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng nhập đầy đủ thông tin'),
                  ),
                );
                return;
              }

              final sortOrder = int.tryParse(sortOrderStr) ?? 1;

              if (sectionToEdit == null) {
                final newSection = FooterSection(
                  id: null, // ✅ null = Backend tự tạo UUID
                  name: name,
                  sortOrder: sortOrder,
                  isActive: true,
                  links: [],
                );
                _footerSections.add(newSection);
              } else {
                sectionToEdit.name = name;
                sectionToEdit.sortOrder = sortOrder;
              }

              _onDataChanged();
              Navigator.pop(context, true);
            },
            child: Text(
              sectionToEdit == null ? 'Thêm' : 'Lưu',
              style: GoogleFonts.montserrat(),
            ),
          ),
        ],
      ),
    );

    nameController.dispose();
    sortOrderController.dispose();
  }

  /// Dialog thêm/sửa Footer Link
  Future<void> _showLinkDialog(
    FooterSection section, [
    FooterLink? linkToEdit,
  ]) async {
    final valueController = TextEditingController(
      text: linkToEdit?.value ?? '',
    );
    FooterIconKey selectedIconKey =
        linkToEdit?.iconKey ?? FooterIconKey.facebook;

    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          linkToEdit == null ? 'Thêm nội dung mới' : 'Sửa nội dung',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
        ),
        content: StatefulBuilder(
          builder: (context, setStateDialog) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<FooterIconKey>(
                value: selectedIconKey,
                decoration: InputDecoration(
                  labelText: 'Loại nội dung',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: FooterIconKey.values
                    .map(
                      (iconKey) => DropdownMenuItem(
                        value: iconKey,
                        child: Text(
                          iconKey.label,
                          style: GoogleFonts.montserrat(fontSize: 12),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setStateDialog(() => selectedIconKey = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: valueController,
                decoration: InputDecoration(
                  labelText: 'Giá trị',
                  hintText: selectedIconKey == FooterIconKey.phone
                      ? '0123456789'
                      : selectedIconKey == FooterIconKey.email
                      ? 'example@email.com'
                      : selectedIconKey == FooterIconKey.address
                      ? 'Địa chỉ văn phòng'
                      : 'https://...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: selectedIconKey == FooterIconKey.address ? 3 : 1,
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: GoogleFonts.montserrat()),
          ),
          ElevatedButton(
            onPressed: () {
              final value = valueController.text.trim();

              if (value.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vui lòng nhập giá trị')),
                );
                return;
              }

              if (linkToEdit == null) {
                final newLink = FooterLink(
                  id: null, // ✅ null = Backend tự tạo UUID
                  sectionId: section
                      .id, // ✅ null nếu section mới, UUID nếu section đã tồn tại
                  iconKey: selectedIconKey,
                  value: value,
                  isActive: true,
                );
                section.links.add(newLink);
              } else {
                linkToEdit.iconKey = selectedIconKey;
                linkToEdit.value = value;
              }

              _onDataChanged();
              Navigator.pop(context, true);
            },
            child: Text(
              linkToEdit == null ? 'Thêm' : 'Lưu',
              style: GoogleFonts.montserrat(),
            ),
          ),
        ],
      ),
    );

    valueController.dispose();
  }

  /// Delete footer section
  void _deleteSection(FooterSection section) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Xóa nhóm Footer?'),
        content: Text('Bạn chắc chắn muốn xóa "${section.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              // Track deleted section ID (chỉ track nếu có id = đã tồn tại trong DB)
              if (section.id != null) {
                context.read<FooterCubit>().trackDeletedSection(section.id!);
              }
              // Remove từ UI
              _footerSections.remove(section);
              _onDataChanged();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Delete footer link
  void _deleteLink(FooterSection section, FooterLink link) {
    // Track deleted link ID (chỉ track nếu có id = đã tồn tại trong DB)
    if (link.id != null) {
      context.read<FooterCubit>().trackDeletedLink(link.id!);
    }
    // Remove từ UI
    section.links.remove(link);
    _onDataChanged();
  }

  // ============================================
  // 💀 SKELETON LOADING
  // ============================================

  /// Build skeleton loading (chỉ hiện lần đầu khi chưa có cache)
  Widget _buildSkeletonLoading() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          // Skeleton for Save button
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            alignment: Alignment.centerRight,
            child: Container(
              width: 180,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Skeleton for Footer card
          _buildSkeletonCard(),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title skeleton
          Container(
            width: 200,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          // 3 section skeletons
          ...[1, 2, 3].map((i) => _buildSkeletonSection()),
          const SizedBox(height: 12),
          // Add button skeleton
          Center(
            child: Container(
              width: 180,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AdminColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Section name skeleton
              Container(
                width: 120,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              // Sort order skeleton
              Container(
                width: 60,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              // Action buttons skeleton
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const Divider(),
          // 2 link skeletons
          ...[1, 2].map(
            (i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 150,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Add link button skeleton
          Container(
            width: 140,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
