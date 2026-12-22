import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  const ProfileScreen({super.key, required this.user});

  String _formatDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return '${d.day}/${d.month}/${d.year}';
  }

  // Hộp thoại sửa họ tên và số điện thoại
  void _editProfile(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final nameController = TextEditingController(text: user.fullName);
    final phoneController = TextEditingController(text: user.phone);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sửa thông tin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Họ và tên'),
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Họ tên không được để trống')),
                );
                return;
              }
              try {
                await UserService().updateProfile(
                  user.id,
                  nameController.text.trim(),
                  phoneController.text.trim(),
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Đã cập nhật thông tin')),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text(UserService.errorMessage(e))),
                );
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  // Hộp thoại đổi mật khẩu
  void _changePassword(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: TextField(
          controller: passController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Mật khẩu mới (tối thiểu 6 ký tự)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              if (passController.text.length < 6) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Mật khẩu tối thiểu 6 ký tự')),
                );
                return;
              }
              try {
                await UserService().changePassword(passController.text);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Đã đổi mật khẩu')),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text(UserService.errorMessage(e))),
                );
              }
            },
            child: const Text('Đổi'),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 45,
            backgroundColor: color.primaryContainer,
            child: Text(
              user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
              style: TextStyle(fontSize: 36, color: color.onPrimaryContainer),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            user.fullName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              _row(Icons.email, 'Email', user.email),
              _row(Icons.phone, 'Số điện thoại', user.phone),
              _row(Icons.badge, 'Vai trò', user.role),
              _row(Icons.verified_user, 'Trạng thái', user.status),
              _row(Icons.calendar_today, 'Ngày tạo', _formatDate(user.createdAt)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _editProfile(context),
          icon: const Icon(Icons.edit),
          label: const Text('Sửa thông tin'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _changePassword(context),
          icon: const Icon(Icons.lock),
          label: const Text('Đổi mật khẩu'),
        ),
      ],
    );
  }
}