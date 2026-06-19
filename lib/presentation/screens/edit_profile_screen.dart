import 'package:flutter/material.dart';

const _kPrimary   = Color(0xFF533AB7);
const _kPrimaryBg = Color(0xFFF4F2FD);
const _kSurface   = Color(0xFFFFFFFF);
const _kTextMain  = Color(0xFF1A1A2E);
const _kTextSub   = Color(0xFF8A8AA0);
const _kRadius    = 14.0;

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPrimaryBg,
      appBar: AppBar(
        backgroundColor: _kPrimaryBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _kTextMain), onPressed: () => Navigator.pop(context)),
        title: const Text('Chỉnh sửa hồ sơ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kTextMain)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Avatar picker ──
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      color: _kPrimaryBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE8E8F0), width: 2),
                    ),
                    child: const Icon(Icons.person_rounded, size: 48, color: _kPrimary),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(color: _kPrimary, shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Name field ──
            _FieldCard(children: [
              _CardField(controller: TextEditingController(), label: 'Tên hiển thị', icon: Icons.person_outline_rounded),
            ]),
            const SizedBox(height: 32),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kRadius)),
                ),
                child: const Text('Lưu thay đổi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              ),
            ),
          ],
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