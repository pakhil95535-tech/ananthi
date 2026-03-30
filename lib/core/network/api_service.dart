import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../features/student/data/models/video.dart';
import '../../main.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../services/session_service.dart';
import 'api_config.dart'; // Import the new config file

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  Uri _uri(String path) {
    String base = ApiConfig.baseUrl;
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalized');
  }

  Future<Map<String, String>> _authJsonHeaders() async {
    final token = await SessionService.instance.getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      headers['Cookie'] = 'jwt=$token';
    }
    return headers;
  }

  Future<dynamic> _handleResponse(
    http.Response res, {
    bool skip401Redirect = false,
    bool isTextApi = false,
  }) async {
    final code = res.statusCode;

    if (code == 401 && !skip401Redirect) {
      await SessionService.instance.clear();
      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
      throw ApiException(code, 'Unauthorized - Please log in again.');
    }

    if (isTextApi && code == 404) {
      return []; // Return empty list for 404 on text API
    }

    dynamic body;
    try {
      body = res.body.isNotEmpty ? json.decode(res.body) : {};
    } catch (_) {
      body = {'message': res.body};
    }
    if (code >= 200 && code < 300) {
      return body;
    } else {
      if (kDebugMode) print('API Error (${res.request?.url}): $code - $body');
      final msg = (body is Map && body['message'] != null)
          ? body['message']
          : (code == 404
                ? 'Not Found (404) – verify the endpoint path and method: ${res.request?.url}'
                : 'HTTP $code');
      throw ApiException(code, msg.toString());
    }
  }

  // Text Content
  Future<void> createText({
    required String content,
    required String backgroundColor,
    required String textColor,
  }) async {
    final res = await http.post(
      _uri(ApiConfig.texts),
      headers: await _authJsonHeaders(),
      body: json.encode({
        'content': content,
        'backgroundColor': backgroundColor,
        'textColor': textColor,
      }),
    );
    await _handleResponse(res, isTextApi: true);
  }

  Future<List<dynamic>> getAllTexts() async {
    final res = await http.get(
      _uri(ApiConfig.texts),
      headers: await _authJsonHeaders(),
    );
    final body = await _handleResponse(res, isTextApi: true);
    if (body is List) return body;
    if (body is Map && body.containsKey('data')) {
      return body['data'] as List<dynamic>;
    }
    return [];
  }

  Future<void> deleteText(String id) async {
    final res = await http.delete(
      _uri('${ApiConfig.texts}/$id'),
      headers: await _authJsonHeaders(),
    );
    await _handleResponse(res);
  }

  // Authentication
  Future<void> signup({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final body = json.encode({
        'name': name,
        'userName': username,
        'email': email,
        'password': password,
      });
      if (kDebugMode) print('Signup Request: $body');
      final res = await http.post(
        _uri('/auth/signup'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );
      await _handleResponse(res, skip401Redirect: true);
    } catch (e) {
      if (e is SocketException) {
        throw ApiException(
          0,
          'Connection failed. Please check your internet connection and try again.',
        );
      }
      if (e.toString().contains('Failed to fetch')) {
        throw ApiException(
          0,
          'Connection failed. This might be a CORS issue on web. Try running Chrome with --disable-web-security.',
        );
      }
      rethrow;
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      final body = jsonEncode({
        'userName': username,
        'email': username,
        'password': password,
      });
      if (kDebugMode) print('Login Request: $body');
      final res = await http.post(
        _uri('/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );
      final data = await _handleResponse(res, skip401Redirect: true);

      // 1. Try extracting token from set-cookie header (jwt=<token>)
      String? token;
      final setCookie = res.headers['set-cookie'];
      if (setCookie != null) {
        final match = RegExp(r'jwt=([^;]+)').firstMatch(setCookie);
        if (match != null) {
          token = match.group(1);
        }
      }

      // 2. Fallback: extract token from JSON response body
      if ((token == null || token.isEmpty) && data is Map) {
        token = (data['token'] ?? data['accessToken'] ?? data['jwt'])
            ?.toString();
      }

      if (token != null && token.isNotEmpty) {
        String? resUser;
        String? resEmail;
        if (data is Map && data['user'] != null) {
          final u = data['user'];
          resUser = u['userName']?.toString() ?? u['name']?.toString();
          resEmail = u['email']?.toString();
        }
        
        await SessionService.instance.saveSession(
          token: token,
          userName: resUser ?? username,
          email: resEmail ?? username, // Fallback to login input
        );
      }
    } catch (e) {
      if (e.toString().contains('Failed to fetch')) {
        throw ApiException(
          0,
          'Connection failed. This might be a CORS issue on web. Try running Chrome with --disable-web-security.',
        );
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final res = await http.post(
        _uri('/auth/logout'),
        headers: await _authJsonHeaders(),
      );
      await _handleResponse(res, skip401Redirect: true);
    } catch (_) {
      // Always clear local session even if server logout fails
    }
    await SessionService.instance.clear();
  }

  // User Info (Handled via SessionService locally as /me is unavailable)

  // Videos
  Future<List<Video>> getPublicVideos() async {
    final res = await http.get(_uri(ApiConfig.getPublicTimeline));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      try {
        final decoded = json.decode(res.body);
        if (decoded is List) {
          return decoded.map((e) => Video.fromJson(e)).toList();
        }
        if (decoded is Map) {
          final list = decoded['videos'] ?? decoded['data'] ?? [];
          return (list is List)
              ? list.map((e) => Video.fromJson(e)).toList()
              : <Video>[];
        }
      } catch (_) {}
      return <Video>[];
    } else {
      await _handleResponse(res); // throw with proper error
      return <Video>[]; // unreachable
    }
  }

  Future<List<Video>> getMyVideos() async {
    final res = await http.get(
      _uri('/api/videos/myvideos'),
      headers: await _authJsonHeaders(),
    );
    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);
      return (decoded is List)
          ? decoded.map((e) => Video.fromJson(e)).toList()
          : <Video>[];
    } else {
      await _handleResponse(res);
      return <Video>[];
    }
  }

  Future<int> getVideoCount() async {
    final res = await http.get(
      _uri('/api/videos/count'),
      headers: await _authJsonHeaders(),
    );
    final data = await _handleResponse(res);
    final count = data['count'] ?? data['total'] ?? data;
    if (count is int) return count;
    if (count is String) return int.tryParse(count) ?? 0;
    return 0;
  }

  Future<void> deleteVideo(String id) async {
    final res = await http.delete(
      _uri('/api/videos/$id'),
      headers: await _authJsonHeaders(),
    );
    await _handleResponse(res);
  }

  Future<void> uploadVideo({
    required String title,
    required File file,
    Function(double)? onProgress,
  }) async {
    final request = MultipartRequestWithProgress(
      'POST',
      _uri('/api/videos/upload'),
      onProgress: onProgress,
    );
    final token = await SessionService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Cookie'] = 'jwt=$token';
    }
    request.fields['title'] = title;
    final mimeType = _mimeTypeFromPath(file.path);
    request.files.add(
      await http.MultipartFile.fromPath(
        'video',
        file.path,
        contentType: mimeType,
      ),
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    await _handleResponse(response);
  }

  Future<void> uploadVideoWeb({
    required String title,
    required Uint8List bytes,
    required String fileName,
    Function(double)? onProgress,
  }) async {
    final request = MultipartRequestWithProgress(
      'POST',
      _uri('/api/videos/upload'),
      onProgress: onProgress,
    );
    final token = await SessionService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Cookie'] = 'jwt=$token';
    }
    request.fields['title'] = title;
    final mimeType = _mimeTypeFromPath(fileName);
    request.files.add(
      http.MultipartFile.fromBytes(
        'video',
        bytes,
        filename: fileName,
        contentType: mimeType,
      ),
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    await _handleResponse(response);
  }

  MediaType _mimeTypeFromPath(String path) {
    final ext = path.toLowerCase().split('.').last;
    switch (ext) {
      case 'mp4':
        return MediaType('video', 'mp4');
      case 'mov':
        return MediaType('video', 'quicktime');
      case 'mkv':
        return MediaType('video', 'x-matroska');
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'gif':
        return MediaType('image', 'gif');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}

class MultipartRequestWithProgress extends http.MultipartRequest {
  final Function(double)? onProgress;

  MultipartRequestWithProgress(super.method, super.url, {this.onProgress});

  @override
  http.ByteStream finalize() {
    final byteStream = super.finalize();
    if (onProgress == null) return byteStream;

    final total = contentLength;
    int bytesRead = 0;

    final transformer = StreamTransformer.fromHandlers(
      handleData: (List<int> data, EventSink<List<int>> sink) {
        bytesRead += data.length;
        if (total > 0) {
          onProgress!(bytesRead / total);
        }
        sink.add(data);
      },
    );

    return http.ByteStream(byteStream.transform(transformer));
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}
