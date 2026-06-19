import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_model.dart';

// Provider cho Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

// Provider lắng nghe Firebase Auth State
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// Provider quan trọng nhất: Cung cấp thông tin UserModel kèm theo Role hiện tại
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider).value;
  if (authState == null) return null;

  return await ref.watch(authRepositoryProvider).getUserData(authState.uid);
});