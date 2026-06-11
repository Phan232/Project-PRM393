import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  AppException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() => message;
}

class ErrorHandler {
  static AppException handleFirebaseAuthException(FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'user-not-found':
        message = 'Email không tồn tại trong hệ thống';
        break;
      case 'wrong-password':
        message = 'Mật khẩu không chính xác';
        break;
      case 'invalid-email':
        message = 'Email không hợp lệ';
        break;
      case 'user-disabled':
        message = 'Tài khoản đã bị vô hiệu hóa';
        break;
      case 'invalid-credential':
        message = 'Email hoặc mật khẩu không đúng';
        break;
      case 'too-many-requests':
        message = 'Quá nhiều lần thử. Vui lòng thử lại sau';
        break;
      case 'weak-password':
        message = 'Mật khẩu không đủ mạnh. Vui lòng chọn mật khẩu khác';
        break;
      case 'email-already-in-use':
        message = 'Email đã được sử dụng cho tài khoản khác';
        break;
      case 'operation-not-allowed':
        message = 'Phương pháp đăng nhập này hiện không khả dụng';
        break;
      case 'network-request-failed':
        message = 'Không thể kết nối. Vui lòng kiểm tra kết nối internet';
        break;
      default:
        message = e.message ?? 'Đã xảy ra lỗi khi xác thực';
    }
    return AppException(
      message: message,
      code: e.code,
      originalException: e,
    );
  }

  static AppException handleFirebaseException(FirebaseException e) {
    String message;
    switch (e.code) {
      case 'permission-denied':
        message = 'Bạn không có quyền thực hiện hành động này';
        break;
      case 'not-found':
        message = 'Dữ liệu không tìm thấy';
        break;
      case 'already-exists':
        message = 'Dữ liệu đã tồn tại';
        break;
      case 'invalid-argument':
        message = 'Đối số không hợp lệ';
        break;
      case 'failed-precondition':
        message = 'Điều kiện tiên quyết không được đáp ứng';
        break;
      case 'aborted':
        message = 'Hoạt động bị hủy bỏ';
        break;
      case 'out-of-range':
        message = 'Giá trị nằm ngoài phạm vi cho phép';
        break;
      case 'unimplemented':
        message = 'Chức năng này chưa được triển khai';
        break;
      case 'internal':
        message = 'Lỗi nội bộ. Vui lòng thử lại sau';
        break;
      case 'unavailable':
        message = 'Dịch vụ hiện không khả dụng. Vui lòng thử lại sau';
        break;
      case 'data-loss':
        message = 'Mất dữ liệu. Vui lòng thử lại';
        break;
      case 'unauthenticated':
        message = 'Bạn cần đăng nhập để thực hiện hành động này';
        break;
      case 'network-request-failed':
        message = 'Không thể kết nối. Vui lòng kiểm tra kết nối internet';
        break;
      default:
        message = e.message ?? 'Đã xảy ra lỗi';
    }
    return AppException(
      message: message,
      code: e.code,
      originalException: e,
    );
  }

  static AppException handleException(dynamic exception) {
    if (exception is FirebaseAuthException) {
      return handleFirebaseAuthException(exception);
    } else if (exception is FirebaseException) {
      return handleFirebaseException(exception);
    } else if (exception is AppException) {
      return exception;
    } else if (exception is TimeoutException) {
      return AppException(
        message: 'Yêu cầu quá lâu. Vui lòng kiểm tra kết nối internet',
        code: 'timeout',
        originalException: exception,
      );
    } else if (exception is SocketException) {
      return AppException(
        message: 'Không thể kết nối. Vui lòng kiểm tra kết nối internet',
        code: 'socket',
        originalException: exception,
      );
    } else {
      return AppException(
        message: exception.toString(),
        originalException: exception,
      );
    }
  }

  static void showErrorDialog(BuildContext context, AppException error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(error.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  static void showErrorSnackBar(BuildContext context, AppException error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
