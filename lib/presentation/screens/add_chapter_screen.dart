import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/manga_provider.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);
const _kRadius    = 14.0;

class AddChapterScreen extends ConsumerStatefulWidget {
  final String mangaId;
  const AddChapterScreen({super.key, required this.mangaId});

  @override
  ConsumerState<AddChapterScreen> createState() => _AddChapterScreenState();
}

class _AddChapterScreenState extends ConsumerState<AddChapterScreen> {
  final _formKey               = GlobalKey<FormState>();
  final _chapterNumController  = TextEditingController();
  final _titleController       = TextEditingController();
  final _pagesController       = TextEditingController();

  bool _isLoading = false;
  int  _inputType = 0; // 0 = URL list, 1 = upload

  List<File>         _selectedFiles    = [];
  List<PlatformFile> _webSelectedFiles = [];

  @override
  void dispose() {
    _chapterNumController.dispose();
    _titleController.dispose();
    _pagesController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.pickFiles(type: FileType.image, allowMultiple: true);
    if (result != null) {
      setState(() {
        if (kIsWeb) _webSelectedFiles = result.files;
        else        _selectedFiles    = result.paths.map((p) => File(p!)).toList();
      });
    }
  }

  Future<List<String>> _uploadFilesToStorage(String chapterNum) async {
    List<String> urls = [];
    final ref = FirebaseStorage.instance.ref();
    final files = kIsWeb ? _webSelectedFiles : _selectedFiles;

    for (final file in files) {
      final bytes = kIsWeb ? (file as PlatformFile).bytes! : await (file as File).readAsBytes();
      final parts = await splitImage(bytes);
      for (int i = 0; i < parts.length; i++) {
        final name    = 'page_${DateTime.now().millisecondsSinceEpoch}_part$i.png';
        final fileRef = ref.child('manga/${widget.mangaId}/chapter_$chapterNum/$name');
        final snap    = await fileRef.putData(parts[i]);
        urls.add(await snap.ref.getDownloadURL());
      }
    }
    return urls;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_inputType == 1 && _selectedFiles.isEmpty && _webSelectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Vui lòng chọn ít nhất một file ảnh!'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final numText = _chapterNumController.text.trim();
      final pages   = _inputType == 0
          ? _pagesController.text.split('\n').map((u) => u.trim()).where((u) => u.isNotEmpty).toList()
          : await _uploadFilesToStorage(numText);

      final titleText  = _titleController.text.trim();
      final finalTitle = titleText.isEmpty ? 'Chương $numText' : titleText;

      await FirebaseFirestore.instance.collection('manga').doc(widget.mangaId).update({
        'chapters': FieldValue.arrayUnion([{
          'chapterNumber': double.tryParse(numText) ?? int.parse(numText),
          'title':         finalTitle,
          'pages':         pages,
          'createdAt':     DateTime.now().toIso8601String(),
        }]),
      });

      ref.invalidate(mangaListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Thêm chương mới thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Lỗi khi lưu chương: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPicked = kIsWeb ? _webSelectedFiles.length : _selectedFiles.length;

    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain),
          onPressed: () => context.pop(),
        ),
        title: const Text('Thêm chương mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Chapter info card ──
                _FormCard(children: [
                  _CardField(
                    controller: _chapterNumController,
                    label: 'Số chương',
                    icon: Icons.format_list_numbered_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Vui lòng nhập số chương' : null,
                  ),
                  const _CardDivider(),
                  _CardField(
                    controller: _titleController,
                    label: 'Tên chương (không bắt buộc)',
                    icon: Icons.bookmark_border_rounded,
                  ),
                ]),
                const SizedBox(height: 20),

                // ── Input type toggle ──
                const Text('Phương thức tải nội dung', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _kTextSub)),
                const SizedBox(height: 10),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
                  ),
                  child: Row(children: [
                    Expanded(child: _TypeTab(label: 'Chuỗi URL', selected: _inputType == 0, onTap: () => setState(() => _inputType = 0))),
                    Expanded(child: _TypeTab(label: 'Upload ảnh', selected: _inputType == 1, onTap: () => setState(() => _inputType = 1))),
                  ]),
                ),
                const SizedBox(height: 16),

                // ── Content input ──
                if (_inputType == 0)
                  Container(
                    decoration: BoxDecoration(
                      color: _kSurface,
                      borderRadius: BorderRadius.circular(_kRadius),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
                    ),
                    child: TextFormField(
                      controller: _pagesController,
                      maxLines: 8,
                      keyboardType: TextInputType.multiline,
                      style: const TextStyle(fontSize: 14, color: _kTextMain),
                      validator: (v) => _inputType == 0 && (v == null || v.trim().isEmpty) ? 'Vui lòng điền link ảnh' : null,
                      decoration: const InputDecoration(
                        hintText: 'https://link1.jpg\nhttps://link2.png\n...',
                        hintStyle: TextStyle(color: _kTextSub, fontSize: 13),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _kSurface,
                      borderRadius: BorderRadius.circular(_kRadius),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
                    ),
                    child: Column(children: [
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _pickImages,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _kDivider, width: 1.5),
                          foregroundColor: _kPrimary,
                          backgroundColor: _kPrimaryBg,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                        label: const Text('Chọn file ảnh (JPG, PNG, WEBP)', style: TextStyle(fontSize: 13)),
                      ),
                      if (totalPicked > 0) ...[
                        const SizedBox(height: 12),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF16A34A)),
                          const SizedBox(width: 6),
                          Text('Đã chọn $totalPicked file ảnh', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF16A34A), fontSize: 13)),
                        ]),
                      ],
                    ]),
                  ),

                const SizedBox(height: 32),

                // ── Submit ──
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _kPrimary.withValues(alpha: 0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kRadius)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(
                      _inputType == 0 ? 'Lưu chương truyện' : 'Upload & Lưu chương',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared widgets ──────────────────────────────────────────

class _TypeTab extends StatelessWidget {
  final String label;
  final bool   selected;
  final VoidCallback onTap;
  const _TypeTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: selected ? _kPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : _kTextSub,
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(_kRadius),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
      ),
      child: Column(children: children),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: _kDivider, indent: 16, endIndent: 16);
}

class _CardField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _CardField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 15, color: _kTextMain),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(color: _kTextSub, fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: _kTextSub),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}

// ── Image split helper (unchanged logic) ───────────────────
Future<List<Uint8List>> splitImage(List<int> bytes) async {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) return [Uint8List.fromList(bytes)];
  if (image.width > image.height) {
    final mid   = image.width ~/ 2;
    final left  = img.copyCrop(image, x: 0,   y: 0, width: mid,                 height: image.height);
    final right = img.copyCrop(image, x: mid,  y: 0, width: image.width - mid,   height: image.height);
    return [Uint8List.fromList(img.encodePng(left)), Uint8List.fromList(img.encodePng(right))];
  }
  return [Uint8List.fromList(bytes)];
}