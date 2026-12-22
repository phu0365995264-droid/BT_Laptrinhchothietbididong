import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

// Màn hình của Admin: danh sách người dùng cập nhật thời gian thực
class UserManagementScreen extends StatelessWidget {
  final String currentUid;
  UserManagementScreen({super.key, required this.currentUid});

  final _service = UserService();

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Xử lý lựa chọn trong menu 3 chấm của người dùng
  Future<void> _handle(BuildContext context, UserModel user, String action) async {
    try {
      if (action == 'role') {
        final newRole = user.role == 'Admin' ? 'User' : 'Admin';
        await _service.updateUserRole(user.id, newRole);
        if (context.mounted) _message(context, 'Đã đổi vai trò thành $newRole');
      } else if (action == 'status') {
        final newStatus = user.status == 'Blocked' ? 'Active' : 'Blocked';
        await _service.updateUserStatus(user.id, newStatus);
        if (context.mounted) {
          _message(context, newStatus == 'Blocked' ? 'Đã khóa tài khoản' : 'Đã mở khóa');
        }
      } else if (action == 'delete') {
        _confirmDelete(context, user);
      }
    } catch (e) {
      if (context.mounted) _message(context, UserService.errorMessage(e));
    }
  }

  void _confirmDelete(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa người dùng'),
        content: Text('Bạn có chắc muốn xóa ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await _service.deleteUser(user.id);
                if (context.mounted) _message(context, 'Đã xóa');
              } catch (e) {
                if (context.mounted) _message(context, UserService.errorMessage(e));
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return StreamBuilder<List<UserModel>>(
      stream: _service.getAllUsersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(UserService.errorMessage(snapshot.error!)));
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return const Center(child: Text('Chưa có người dùng nào'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final isMe = user.id == currentUid;
            final blocked = user.status == 'Blocked';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.primaryContainer,
                  child: Text(user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?'),
                ),
                title: Text(
                  isMe ? '${user.fullName} (Bạn)' : user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.email),
                    Text(
                      '${user.role} • ${user.status}',
                      style: TextStyle(
                        color: blocked ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                isThreeLine: true,
                // Không cho Admin tự khóa/xóa chính mình
                trailing: isMe
                    ? null
                    : PopupMenuButton<String>(
                  onSelected: (action) => _handle(context, user, action),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'role',
                      child: Text(user.role == 'Admin' ? 'Đổi thành User' : 'Đổi thành Admin'),
                    ),
                    PopupMenuItem(
                      value: 'status',
                      child: Text(blocked ? 'Mở khóa' : 'Khóa tài khoản'),
                    ),
                    const PopupMenuItem(value: 'delete', child: Text('Xóa người dùng')),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}