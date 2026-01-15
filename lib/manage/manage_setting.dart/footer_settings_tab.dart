import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/manage_setting.dart/setting_model.dart';

class FooterSettingsTab extends StatefulWidget {
  final List<FooterSection> footerSections;
  final VoidCallback onDataChanged;
  final VoidCallback onSaveAll;

  const FooterSettingsTab({
    Key? key,
    required this.footerSections,
    required this.onDataChanged,
    required this.onSaveAll,
  }) : super(key: key);

  @override
  State<FooterSettingsTab> createState() => _FooterSettingsTabState();
}

class _FooterSettingsTabState extends State<FooterSettingsTab> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Save All button at top
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: widget.onSaveAll,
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
              ...widget.footerSections.map(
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
                  id: DateTime.now().toString(),
                  name: name,
                  sortOrder: sortOrder,
                  links: [],
                );
                widget.footerSections.add(newSection);
              } else {
                sectionToEdit.name = name;
                sectionToEdit.sortOrder = sortOrder;
              }

              widget.onDataChanged();
              setState(() {});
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
                  id: DateTime.now().toString(),
                  sectionId: section.id,
                  iconKey: selectedIconKey,
                  value: value,
                );
                section.links.add(newLink);
              } else {
                linkToEdit.iconKey = selectedIconKey;
                linkToEdit.value = value;
              }

              widget.onDataChanged();
              setState(() {});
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
              widget.footerSections.remove(section);
              widget.onDataChanged();
              setState(() {});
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
    section.links.remove(link);
    widget.onDataChanged();
    setState(() {});
  }
}
