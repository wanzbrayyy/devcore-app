import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// PASTIKAN IP/DOMAIN BENAR (NODE.JS PORT 5000)
const String API_URL = "https://wanzofc-dev.vercel.app/api";

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: API_URL,
    // FIX: NAIKKAN TIMEOUT JADI 5 MENIT (300 DETIK)
    connectTimeout: const Duration(seconds: 300), 
    receiveTimeout: const Duration(seconds: 300),
    sendTimeout: const Duration(seconds: 300),
    contentType: 'application/json',
    validateStatus: (status) => status! < 500,
  ));
  
  static String? _token;
  static Map<String, dynamic>? _user;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    final userStr = prefs.getString('user');
    
    if (userStr != null) {
      try {
        _user = jsonDecode(userStr);
      } catch (e) {
        await logout();
      }
    }

    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null && _token!.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) await logout();
        return handler.next(e);
      },
    ));
  }

  static bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  static bool get isAdmin => _user?['role'] == 'admin';
  static bool get isDemon => _user?['role'] == 'demon' || isAdmin;
  static Map<String, dynamic>? get user => _user;

  // --- AUTH METHODS ---
  static Future<void> login(String username, String password) async {
    final res = await _dio.post('/auth/login', data: {"username": username, "password": password});
    if (res.statusCode == 200) await _saveAuth(res.data);
    else throw res.data['message'] ?? "Login Failed";
  }

  static Future<void> register(String username, String password, String aiName, String devName) async {
    final res = await _dio.post('/auth/register', data: {
      "username": username, "password": password, "aiName": aiName, "devName": devName
    });
    if (res.statusCode != 201) throw res.data['message'] ?? "Registration Failed";
  }

  static Future<void> refreshProfile() async {
    try {
      final res = await _dio.get('/auth/me');
      if (res.statusCode == 200) {
        final newData = res.data;
        if (_token != null) newData['token'] = _token;
        await _saveAuth(newData);
      }
    } catch (e) {}
  }

  // UPLOAD AVATAR
  static Future<void> uploadAvatar(File file) async {
    String fileName = file.path.split('/').last;
    FormData formData = FormData.fromMap({
      "image": await MultipartFile.fromFile(file.path, filename: fileName),
    });

    final res = await _dio.post('/auth/avatar', data: formData);
    if (res.statusCode == 200) {
      await refreshProfile(); 
    } else {
      throw res.data['message'] ?? "Upload Failed";
    }
  }

  // UPLOAD CHAT MEDIA
  static Future<String> uploadChatMedia({File? file, Uint8List? bytes, String? filename}) async {
    FormData formData;
    
    if (file != null) {
      formData = FormData.fromMap({
        "media": await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
      });
    } else if (bytes != null) {
      formData = FormData.fromMap({
        "media": MultipartFile.fromBytes(bytes, filename: filename ?? 'sticker.png'),
      });
    } else {
      throw "No file data provided";
    }

    final res = await _dio.post('/game/upload', data: formData);
    if (res.statusCode == 200) {
      return res.data['url']; 
    } else {
      throw res.data['message'] ?? "Media Upload Failed";
    }
  }

  static Future<void> _saveAuth(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    if (data['token'] != null) _token = data['token'];
    _user = data;
    if (_token != null) await prefs.setString('token', _token!);
    await prefs.setString('user', jsonEncode(data));
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _token = null;
    _user = null;
  }

  // --- GENERIC METHODS ---
  static Future<dynamic> get(String endpoint) async {
    final res = await _dio.get(endpoint);
    if (res.statusCode == 200) return res.data;
    throw res.data['message'] ?? "Request Failed";
  }

  static Future<dynamic> post(String endpoint, dynamic data) async {
    final res = await _dio.post(endpoint, data: data);
    if (res.statusCode == 200 || res.statusCode == 201) return res.data;
    throw res.data['message'] ?? "Request Failed";
  }
  
  static Future<dynamic> delete(String endpoint) async {
    final res = await _dio.delete(endpoint);
    if (res.statusCode == 200) return res.data;
    throw res.data['message'] ?? "Delete Failed";
  }

  // Helper Error Formatting
  static String _handleError(dynamic e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        return "Server is taking too long (Timeout). Please try regenerating.";
      }
      return e.response?.data is Map ? (e.response?.data['message'] ?? e.message) : e.message;
    }
    return e.toString();
  }
}
