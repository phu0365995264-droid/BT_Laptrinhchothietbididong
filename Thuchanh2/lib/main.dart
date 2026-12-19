import 'package:flutter/material.dart';
import 'widgets/app_drawer.dart';
import 'pages/travel_tabs_page.dart';
import 'pages/user_form_page.dart';

void main() {
  runApp(const Lab2App());
}

// Widget gốc: cấu hình MaterialApp và ThemeData
class Lab2App extends StatelessWidget {
  const Lab2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 2 - Form and Navigation',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainShellPage(),
    );
  }
}

// Trang khung: AppBar + Drawer + BottomNavigationBar
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0; // tab đang chọn

  // Nội dung body theo tab
  Widget _buildBody() {
    if (_selectedIndex == 0) {
      return const TravelTabsPage();
    } else if (_selectedIndex == 1) {
      // Tab Tìm kiếm: nút mở form bằng Navigator.push
      return Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UserFormPage()),
            );
          },
          child: const Text('Mở form nhập thông tin'),
        ),
      );
    } else {
      // Tab Chụp ảnh: hiển thị ảnh asset, đổi bố cục khi xoay màn hình
      return OrientationBuilder(
        builder: (context, orientation) {
          final img = Image.asset('assets/images/anhdaidien.png',
              height: 200, fit: BoxFit.cover);
          if (orientation == Orientation.portrait) {
            return Center(child: img);
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [img, const SizedBox(width: 16), const Text('Chế độ ngang')],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trần Minh Phú')),
      drawer: const AppDrawer(),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Tìm kiếm'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Chụp ảnh'),
        ],
      ),
    );
  }
}