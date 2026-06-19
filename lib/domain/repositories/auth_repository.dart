import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Theo dõi trạng thái Auth thay đổi
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Lấy thông tin chi tiết user từ Firestore
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromJson(doc.data()!);
    }
    return null;
  }

  // Đăng ký tài khoản mới (Mặc định cấp quyền 'user')
  Future<UserCredential> signUpWithEmail(String email, String password, String username) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);

    if (credential.user != null) {
      final newUser = UserModel(
        uid: credential.user!.uid,
        email: email,
        username: username,
        role: 'user',
        avatar: '',
      );
      await _firestore.collection('users').doc(credential.user!.uid).set(newUser.toJson());
    }
    return credential;
  }

  // Đăng nhập Email/Password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Đăng nhập Ẩn danh (Guest)
  Future<UserCredential> signInAnonymously() async {
    final credential = await _auth.signInAnonymously();
    if (credential.user != null) {
      final guestUser = UserModel(
        uid: credential.user!.uid,
        email: '',
        username: 'Khách Đọc Truyện',
        role: 'guest',
        avatar: '',
      );
      await _firestore.collection('users').doc(credential.user!.uid).set(guestUser.toJson());
    }
    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Chuyển đổi mã lỗi Firebase thành thông báo tiếng Việt dễ hiểu
      String message = 'Đã có lỗi xảy ra';
      if (e.code == 'user-not-found') {
        message = 'Email này chưa được đăng ký trong hệ thống.';
      } else if (e.code == 'invalid-email') {
        message = 'Định dạng email không hợp lệ.';
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Không thể gửi email khôi phục. Vui lòng thử lại.');
    }
  }

  // Thêm vào trong class AuthRepository ở file lib/data/repositories/auth_repository.dart
  Future<void> requestToBeCreator(String uid, String reason) async {
    // Tạo một bản ghi yêu cầu phê duyệt gửi lên cho Admin
    await _firestore.collection('creator_requests').doc(uid).set({
      'userId': uid,
      'reason': reason,
      'status': 'pending', // pending, approved, rejected
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }
}