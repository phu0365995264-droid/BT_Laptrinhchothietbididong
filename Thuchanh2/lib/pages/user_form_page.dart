import 'package:flutter/material.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _hoController = TextEditingController();
  final _tenController = TextEditingController();
  final _ngaySinhController = TextEditingController();
  String _gender = 'Nam';
  double _age = 18;

  String? _check(String? value) {
    if (value == null || value.trim().length <= 3) {
      return 'Phải nhập hơn 3 ký tự';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _ngaySinhController.text =
        '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _clearForm() {
    _formKey.currentState!.reset();
    _hoController.clear();
    _tenController.clear();
    _ngaySinhController.clear();
    setState(() {
      _gender = 'Nam';
      _age = 18;
    });
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final hoTen = '${_hoController.text} ${_tenController.text}';
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Chúc mừng!'),
          content: Text('Chúc mừng $hoTen đã gửi thông tin thành công.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
      _clearForm();
    }
  }

  @override
  void dispose() {
    _hoController.dispose();
    _tenController.dispose();
    _ngaySinhController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nhập thông tin')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hoController,
                      decoration: const InputDecoration(labelText: 'Họ'),
                      validator: _check,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _tenController,
                      decoration: const InputDecoration(labelText: 'Tên'),
                      validator: _check,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Giới tính:'),
                  Radio<String>(
                    value: 'Nam',
                    groupValue: _gender,
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                  const Text('Nam'),
                  Radio<String>(
                    value: 'Nữ',
                    groupValue: _gender,
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                  const Text('Nữ'),
                ],
              ),
              Text('Độ tuổi: ${_age.round()}'),
              Slider(
                value: _age,
                min: 0,
                max: 100,
                divisions: 100,
                label: _age.round().toString(),
                onChanged: (v) => setState(() => _age = v),
              ),
              TextFormField(
                controller: _ngaySinhController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Ngày sinh',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng chọn ngày sinh';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Gửi'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearForm,
                      child: const Text('Đặt lại'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}