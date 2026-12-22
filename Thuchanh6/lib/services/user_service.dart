import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;

  // đăng nhập/đăng xuất là tự phát sinh sựu kiện
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đổi mã lỗi Firebase thành câu tiếng Việt
  static String errorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'weak-password':
          return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
        case 'email-already-in-use':
          return 'Email này đã được đăng ký';
        case 'user-not-found':
          return 'Không tìm thấy tài khoản với email này';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email hoặc mật khẩu không đúng';
        case 'invalid-email':
          return 'Email không hợp lệ';
        case 'too-many-requests':
          return 'Thử quá nhiều lần, hãy đợi một lúc';
        case 'network-request-failed':
          return 'Không có kết nối mạng';
        case 'requires-recent-login':
          return 'Hãy đăng xuất và đăng nhập lại rồi thử lại';
      }
      return 'Lỗi xác thực: ${e.code}';
    }
    if (e is FirebaseException) return 'Lỗi cơ sở dữ liệu: ${e.message}';
    return e.toString().replaceFirst('Exception: ', '');
  }

  // Đăng ký: tạo tài khoản Auth rồi tự tạo hồ sơ tại /users/{uid}
  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (res.user != null) {
        await res.user!.updateDisplayName(fullName);
        UserModel newUser = UserModel(
          id: res.user!.uid,
          fullName: fullName,
          email: email,
          phone: phone,
          role: 'User',
          status: 'Active',
          createdAt: DateTime.now().toIso8601String(),
        );
        await _dbRef.child('users/${res.user!.uid}').set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập: nếu tài khoản bị khóa thì đăng xuất ngay và báo lỗi
  Future<void> signIn(String email, String password) async {
    final res = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final snap = await _dbRef.child('users/${res.user!.uid}').get();
    if (!snap.exists) {
      await _auth.signOut();
      throw Exception('Tài khoản đã bị xóa');
    }
    if (UserModel.fromSnapshot(snap).status == 'Blocked') {
      await _auth.signOut();
      throw Exception('Tài khoản đã bị khóa');
    }
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() {
    return _auth.signOut();
  }

  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser!.updatePassword(newPassword);
  }



  // Theo dõi hồ sơ 1 người dùng theo thời gian thực
  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return UserModel.fromSnapshot(event.snapshot);
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      List<UserModel> usersList = [];
      if (event.snapshot.value != null) {
        final dataMap = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key);
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
      }
      return usersList;
    });
  }

  Future<void> updateProfile(String uid, String fullName, String phone) async {
    await _dbRef.child('users/$uid').update({'fullName': fullName, 'phone': phone});
    if (_auth.currentUser?.uid == uid) {
      await _auth.currentUser!.updateDisplayName(fullName);
    }
  }

  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  // Xóa hồ sơ trong Realtime Database
  Future<void> deleteUser(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }
}