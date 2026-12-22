import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';
import 'user_management_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = UserService();
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final uid = _service.currentUser!.uid;
    // Theo dõi hồ sơ theo thời gian thực
    return StreamBuilder<UserModel?>(
      stream: _service.getUserStream(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text(UserService.errorMessage(snapshot.error!))),
          );
        }
        final user = snapshot.data;
        // Chưa có hồ sơ (đang tải hoặc đã bị xóa)
        if (user == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('Đang tải hồ sơ...'),
                  TextButton(
                    onPressed: () => _service.signOut(),
                    child: const Text('Đăng xuất'),
                  ),
                ],
              ),
            ),
          );
        }
        // Bị Admin khóa khi đang dùng: tự đăng xuất
        if (user.status == 'Blocked') {
          WidgetsBinding.instance.addPostFrameCallback((_) => _service.signOut());
          return const Scaffold(
            body: Center(child: Text('Tài khoản đã bị khóa')),
          );
        }

        final isAdmin = user.role == 'Admin';
        // Admin có 2 tab, User thường chỉ có Hồ sơ
        final tab = isAdmin ? _index : 0;
        final pages = [
          ProfileScreen(user: user),
          if (isAdmin) UserManagementScreen(currentUid: uid),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(tab == 0 ? 'Hồ sơ cá nhân' : 'Quản lý người dùng'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Đăng xuất',
                onPressed: () => _service.signOut(),
              ),
            ],
          ),
          body: pages[tab],
          bottomNavigationBar: isAdmin
              ? BottomNavigationBar(
            currentIndex: tab,
            onTap: (i) => setState(() => _index = i),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Hồ sơ'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.admin_panel_settings), label: 'Quản lý'),
            ],
          )
              : null,
        );
      },
    );
  }
}