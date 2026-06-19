import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kDivider   = Color(0xFFE8E8F0);
const _kRadius    = 14.0;

class AddMangaScreen extends StatefulWidget {
  const AddMangaScreen({super.key});

  @override
  State<AddMangaScreen> createState() => _AddMangaScreenState();
}

class _AddMangaScreenState extends State<AddMangaScreen> {
  final _formKey             = GlobalKey<FormState>();
  final _titleController     = TextEditingController();
  final _authorController    = TextEditingController();
  final _coverUrlController  = TextEditingController();
  final _descController      = TextEditingController();
  String _selectedType = 'Manga';
  bool   _isLoading    = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _coverUrlController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveManga() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('manga').add({
        'title':       _titleController.text.trim(),
        'author':      _authorController.text.trim(),
        'coverUrl':    _coverUrlController.text.trim(),
        'description': _descController.text.trim(),
        'type':        _selectedType,
        'creatorId':   currentUser?.uid,
        'createdAt':   DateTime.now().toIso8601String(),
        'chapters':    [],
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Đăng truyện mới thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        context.pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Lỗi: $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain),
          onPressed: () => context.pop(),
        ),
        title: const Text('Đăng truyện mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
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
                // ── Form card ──
                _FormCard(children: [
                  _CardField(
                    controller: _titleController,
                    label: 'Tên truyện',
                    icon: Icons.book_outlined,
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tên truyện' : null,
                  ),
                  const _CardDivider(),
                  _CardField(
                    controller: _authorController,
                    label: 'Tác giả',
                    icon: Icons.person_outline_rounded,
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tác giả' : null,
                  ),
                  const _CardDivider(),
                  _CardField(
                    controller: _coverUrlController,
                    label: 'Link ảnh bìa (URL)',
                    icon: Icons.image_outlined,
                    keyboardType: TextInputType.url,
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập link ảnh bìa' : null,
                  ),
                ]),
                const SizedBox(height: 16),

                // ── Type selector ──
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(_kRadius),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
                  ),
                  child: Row(children: [
                    const Icon(Icons.category_outlined, size: 18, color: _kTextSub),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 15, color: _kTextMain),
                        hint: const Text('Phân loại', style: TextStyle(color: _kTextSub)),
                        items: ['Manga', 'Manhwa', 'Comic']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedType = v!),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // ── Description ──
                Container(
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(_kRadius),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 2))],
                  ),
                  child: TextFormField(
                    controller: _descController,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 15, color: _kTextMain),
                    decoration: const InputDecoration(
                      hintText: 'Tóm tắt truyện (không bắt buộc)',
                      hintStyle: TextStyle(color: _kTextSub, fontSize: 14),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 52),
                        child: Icon(Icons.notes_rounded, size: 18, color: _kTextSub),
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ── Submit ──
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSaveManga,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _kPrimary.withValues(alpha: 0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kRadius)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Xuất bản truyện', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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