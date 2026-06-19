import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

void showCreatorRequestDialog(BuildContext context, WidgetRef ref, String uid) {
  final reasonController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Đăng ký làm Creator / Translator'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Vui lòng nhập lý do hoặc tên nhóm dịch của bạn để Admin xét duyệt quyền đăng truyện:'),
          const SizedBox(height: 12),
          TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Ví dụ: Tôi muốn dịch bộ truyện X, tôi là đại diện nhóm dịch Y...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (reasonController.text.trim().isEmpty) return;

            // Gọi hàm lưu thông tin đăng ký lên Firestore
            await ref.read(authRepositoryProvider).requestToBeCreator(
              uid,
              reasonController.text.trim(),
            );

            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yêu cầu của bạn đã được gửi tới Admin duyệt!')),
              );
            }
          },
          child: const Text('Gửi yêu cầu'),
        ),
      ],
    ),
  );
}