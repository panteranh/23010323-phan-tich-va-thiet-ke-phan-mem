import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);
const _kRadius    = 14.0;

class EditMangaScreen extends StatefulWidget {
  final String mangaId;
  final dynamic mangaData;
  const EditMangaScreen({super.key, required this.mangaId, this.mangaData});

  @override
  State<EditMangaScreen> createState() => _EditMangaScreenState();
}

class _EditMangaScreenState extends State<EditMangaScreen> {
  final _formKey         = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _coverController;
  late TextEditingController _statusController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController  = TextEditingController(text: widget.mangaData?.title   ?? '');
    _coverController  = TextEditingController(text: widget.mangaData?.coverUrl ?? '');
    _statusController = TextEditingController(text: widget.mangaData?.status  ?? '');
  }

  Future<void> _updateManga() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('manga').doc(widget.mangaId).update({
        'title':    _titleController.text.trim(),
        'coverUrl': _coverController.text.trim(),
        'status':   _statusController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Cập nhật truyện thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        context.pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain), onPressed: () => context.pop()),
        title: const Text('Sửa thông tin truyện', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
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
                _FieldCard(children: [
                  _CardField(controller: _titleController, label: 'Tên bộ truyện', icon: Icons.book_outlined, validator: (v) => v!.isEmpty ? 'Không được để trống' : null),
                  const _Divider(),
                  _CardField(controller: _coverController, label: 'Link ảnh bìa', icon: Icons.image_outlined),
                  const _Divider(),
                  _CardField(controller: _statusController, label: 'Trạng thái', icon: Icons.flag_outlined),
                ]),
                const SizedBox(height: 32),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateManga,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimary, foregroundColor: Colors.white,
                      disabledBackgroundColor: _kPrimary.withValues(alpha: 0.5),
                      elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kRadius)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Lưu thay đổi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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

class _FieldCard extends StatelessWidget {
  final List<Widget> children;
  const _FieldCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _kSurface,
      borderRadius: BorderRadius.circular(_kRadius),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
    ),
    child: Column(children: children),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Divider(height: 1, thickness: 1, color: _kDivider, indent: 16, endIndent: 16);
}

class _CardField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;

  const _CardField({required this.controller, required this.label, required this.icon, this.validator});

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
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