import 'package:flutter/material.dart';

//giữ dữ liệu bán kính và kiểm tra hợp lệ (tách khỏi giao diện)
class ContainerDimensionController extends ChangeNotifier {
  double _radius = 50.0;
  String? _error;

  double get radius => _radius;
  String? get error => _error;

  void updateRadius(String text) {
    final value = double.tryParse(text);
    if (value == null || value < 10 || value > 200) {
      _error = 'Bán kính phải từ 10 đến 200';
    } else {
      _error = null;
      _radius = value;
    }
    notifyListeners();
  }
}