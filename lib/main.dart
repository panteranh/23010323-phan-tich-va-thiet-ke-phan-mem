import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/forgot_password_screen.dart';
import 'presentation/screens/admin_requests_screen.dart';
import 'presentation/screens/add_manga_screen.dart';
import 'presentation/screens/add_chapter_screen.dart';
import 'presentation/screens/manga_detail_screen.dart';
import 'presentation/screens/creator_studio_screen.dart';
import 'presentation/screens/edit_manga_screen.dart';
import 'presentation/screens/manage_chapters_screen.dart';
import 'presentation/screens/reader_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/edit_profile_screen.dart';
import 'presentation/screens/change_password_screen.dart';
import 'presentation/screens/blocked_users_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Khởi tạo Firebase cấu hình thực tế
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MangaK Reader',
      debugShowCheckedModeBanner: false,

      // Thiết lập giao diện Material 3 tự động chuyển Dark / Light Mode
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.deepPurple,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
      ),
      themeMode: ThemeMode.system, // Tự động đồng bộ theo hệ thống Android

      // Cấu hình định tuyến di chuyển giữa các màn hình
      routerConfig: _router,
    );
  }
}

// Hệ thống điều hướng (Routing) toàn app
final GoRouter _router = GoRouter(
  initialLocation: '/login',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/admin/requests',
      builder: (context, state) => const AdminRequestsScreen(),
    ),
    GoRoute(
      path: '/creator/add-manga',
      builder: (context, state) => const AddMangaScreen(),
    ),
    GoRoute(
      path: '/manga',
      builder: (context, state) => const HomeScreen(), // Nếu vào nhầm /manga thì đá về HomeScreen luôn
    ),
    GoRoute(
      path: '/manga/:id',
      builder: (context, state) {
        final mangaId = state.pathParameters['id']!;
        return MangaDetailScreen(mangaId: mangaId);
      },
    ),
    GoRoute(
      path: '/add-chapter/:mangaId',
      builder: (context, state) => AddChapterScreen(mangaId: state.pathParameters['mangaId']!),
    ),
    // Trong mảng routes của GoRouter tại lib/main.dart
    GoRoute(
      path: '/creator/studio',
      builder: (context, state) => const CreatorStudioScreen(),
    ),
    // Route dành cho màn hình Quản lý Chương
    GoRoute(
      path: '/creator/manage-chapters/:mangaId',
      builder: (context, state) {
        final mangaId = state.pathParameters['mangaId']!;
        return ManageChaptersScreen(mangaId: mangaId);
      },
    ),

// Route dành cho màn hình Sửa Truyện
    GoRoute(
      path: '/creator/edit-manga/:mangaId',
      builder: (context, state) {
        final mangaId = state.pathParameters['mangaId']!;
        final manga = state.extra; // Lấy object manga truyền qua extra
        return EditMangaScreen(mangaId: mangaId, mangaData: manga);
      },
    ),
    GoRoute(
      // BẮT BUỘC: Viết chính xác các tên tham số có dấu hai chấm ':'
      path: '/reader/:mangaId/:chapterId',
      builder: (context, state) {
        final mangaId = state.pathParameters['mangaId']!;
        final chapterId = state.pathParameters['chapterId']!;

        // Ép kiểu ép buộc (Cast) để lấy an toàn gói dữ liệu map truyền từ MangaDetailScreen sang
        final extraData = state.extra as Map<String, dynamic>;

        return ReaderScreen(
          mangaId: mangaId,
          chapterId: chapterId,
          mangaType: extraData['mangaType'] ?? 'manga',
          chapterTitle: extraData['chapterTitle'] ?? 'Đang đọc chương',
          pages: List<String>.from(extraData['pages'] ?? []),
        );
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(), // Tên màn hình sửa hồ sơ của bạn
    ),
    GoRoute(
      path: '/profile/change-password',
      builder: (context, state) => const ChangePasswordScreen(), // Tên màn hình đổi mật khẩu
    ),
    GoRoute(
      path: '/profile/blocked-users',
      builder: (context, state) => const BlockedUsersScreen(),
    ),
  ],
  redirect: (context, state) {
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;
    final isGoingToLogin = state.matchedLocation == '/login';
    final isGoingToRegister = state.matchedLocation == '/register';
    final isGoingToForgot = state.matchedLocation == '/forgot-password';

    if (!isLoggedIn && !isGoingToLogin && !isGoingToRegister && !isGoingToForgot) {
      return '/login'; // Chưa đăng nhập thì ép ở màn Login
    }
    if (isLoggedIn && isGoingToLogin) {
      return '/'; // Đã vào được Auth (Guest/User) thì đá thẳng về Home
    }
    return null;
  },
);