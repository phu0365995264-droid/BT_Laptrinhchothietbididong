import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // bộ lọc chỉ nhận số
import 'package:provider/provider.dart';
import '../controllers/container_dimension_controller.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page 1')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Consumer<ContainerDimensionController>(
              builder: (context, controller, child) {
                return Column(
                  children: [
                    // Hình tròn theo _radius
                    Container(
                      width: controller.radius,
                      height: controller.radius,
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Chỉ nhận số 0-9; lỗi hiện chữ đỏ bên dưới ô
                    TextField(
                      controller: _textController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Bán kính (10 - 200)',
                        errorText: controller.error,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // Gọi hàm của controller
                context
                    .read<ContainerDimensionController>()
                    .updateRadius(_textController.text);
              },
              child: const Text('Cập nhật'),
            ),
            const SizedBox(height: 12),
            // Page1 sangg Page2 bằng pushNamed
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/second'),
              child: const Text('Sang Page 2'),
            ),
          ],
        ),
      ),
    );
  }
}