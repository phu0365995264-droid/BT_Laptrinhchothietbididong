import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;


const String apiKey = 'free_user_2d03a08a12316bc1928db232cc003e7dcbbfa5b98564da77';

// Đổi lỗi kỹ thuật thành câu dễ hiểu
String errorMessage(Object e) {
  if (e is SocketException) return 'Không có kết nối mạng';
  if (e is TimeoutException) return 'Hết thời gian chờ, hãy thử lại';
  if (e is FormatException) return 'Phản hồi từ máy chủ không hợp lệ';
  return e.toString().replaceFirst('Exception: ', '');
}

// Bước 1: GET lấy fact ngẫu nhiên, giải mã JSON lấy trường 'fact'
Future<String?> getRandomFact() async {
  final response = await http
      .get(Uri.parse('https://catfact.ninja/fact'))
      .timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw Exception('Lỗi máy chủ: ${response.statusCode}');
  }
  final data = jsonDecode(response.body);
  return data['fact'];
}

// POST dùng chung: trả về null nếu thành công, ngược lại trả về nội dung lỗi
Future<String?> _post(String path, String email, String password) async {
  try {
    final response = await http
        .post(
      Uri.parse('https://reqres.in/api/$path'),
      headers: {'Content-Type': 'application/json', 'x-api-key': apiKey},
      body: jsonEncode({'email': email, 'password': password}),
    )
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['token'] != null) {
      return null;
    }
    return data['error']?.toString() ?? 'Thất bại (${response.statusCode})';
  } catch (e) {
    return errorMessage(e);
  }
}

Future<String?> registerAPI(String email, String password) {
  return _post('register', email, password);
}

Future<String?> loginAPI(String email, String password) {
  return _post('login', email, password);
}