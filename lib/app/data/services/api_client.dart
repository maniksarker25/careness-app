import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/request/request.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import 'api_check.dart';
import 'error_response.dart';

class ApiClient extends GetxService {
  static var client = http.Client();

  static const String noInternetMessage = "Can't connect to the internet!";
  static const int timeoutInSeconds = 30;

  static String bearerToken = "";

  static String get languageCode =>
      (Get.locale?.languageCode == 'de') ? 'de' : 'en';

  static String get timezoneOffsetMinutes =>
      DateTime.now().timeZoneOffset.inMinutes.toString();

  /// Single gatekeeper for all debug logging.
  /// Completely silent in Release builds — no-op at the call-site level.
  static void _safeLog(String message, {String tag = 'ApiClient'}) {
    if (kReleaseMode) return; // Hard stop — nothing leaves in production
    if (kDebugMode) {
      log(message, name: tag);
    }
  }

  /// Masks sensitive fields in a response body string before logging.
  /// Redacts: Authorization / Bearer tokens, email addresses, phone numbers.
  static String _maskResponseBody(String body) {
    // Mask Bearer tokens (eyJ...)
    body = body.replaceAllMapped(
      RegExp(r'(eyJ[A-Za-z0-9-_]+\.[A-Za-z0-9-_]+\.[A-Za-z0-9-_]*)'),
      (_) => '[TOKEN_MASKED]',
    );
    // Mask email addresses
    body = body.replaceAllMapped(
      RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+'),
      (_) => '[EMAIL_MASKED]',
    );
    // Mask phone numbers (common formats: +44..., 01..., 07...)
    body = body.replaceAllMapped(
      RegExp(r'(?<![\w])(\+?\d[\d\s\-().]{7,}\d)(?![\w])'),
      (_) => '[PHONE_MASKED]',
    );
    // Mask explicit Authorization header values in body strings
    body = body.replaceAllMapped(
      RegExp(r'(Authorization[":\s]+)[^"\s,}]+', caseSensitive: false),
      (m) => '${m.group(1)}[MASKED]',
    );
    return body;
  }

  static void _logRequest(
      String method, String uri, Map<String, String>? headers,
      [dynamic body]) {
    final Map<String, String> headersToUse = headers ?? {};
    final maskedHeaders = _maskHeaders(headersToUse);
    final bodyStr = body != null ? _maskResponseBody(body.toString()) : '';
    _safeLog(
      '====> API Call ($method): $uri\nHeader: $maskedHeaders${bodyStr.isNotEmpty ? '\nBody: $bodyStr' : ''}',
      tag: '📡 Request',
    );
  }

  static void _logResponse(int statusCode, String uri, String body) {
    _safeLog(
      _maskResponseBody(body),
      tag: '📡 Response [$statusCode] $uri',
    );
  }

  static void _logError(String uri, dynamic error) {
    _safeLog(
      'Error for $uri: ${error?.toString()}',
      tag: '❌ API Error',
    );
  }

  // execute http get request with optional query parameters and auth headers
  static Future<Response> getData(
    String uri, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

    final Map<String, String> mainHeaders = {
      'Content-Type': 'application/json',
      if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
      'Accept-Language': languageCode,
      'X-Timezone-Offset': timezoneOffsetMinutes,
    };
    try {
      Uri url = Uri.parse(ApiUrl.baseUrl + uri);
      // Merge query parameter map into uri queryParameters to ensure server receives pagination parameters
      if (query != null && query.isNotEmpty) {
        final Map<String, dynamic> mergedQuery = {
          ...url.queryParameters,
          ...query.map((k, v) => MapEntry(k, v.toString())),
        };
        url = url.replace(queryParameters: mergedQuery);
      }

      _logRequest('GET', url.toString(), headers ?? mainHeaders);

      final http.Response response = await client
          .get(
            url,
            headers: headers ?? mainHeaders,
          )
          .timeout(const Duration(seconds: timeoutInSeconds));
      _logResponse(response.statusCode, url.toString(), response.body);

      return handleResponse(response, uri);
    } catch (e) {
      _logError(uri, e);
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  ///================================================================patch Method============================///
  static Future<Response> patchData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
    bool isBody = true,
  }) async {
    bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

    var mainHeaders = {
      'Content-Type': 'application/json',
      if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
      'Accept-Language': languageCode,
      'X-Timezone-Offset': timezoneOffsetMinutes,
    };
    try {
      _logRequest('PATCH', uri, headers ?? mainHeaders, isBody ? body : null);

      http.Response response = await client
          .patch(
            Uri.parse(ApiUrl.baseUrl + uri),
            body: isBody ? body : null,
            headers: headers ?? mainHeaders,
          )
          .timeout(const Duration(seconds: timeoutInSeconds));
      _logResponse(response.statusCode, uri, response.body);
      return handleResponse(response, uri);
    } catch (e) {
      _logError(uri, e);

      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  ///================================================================PostMethod============================///
  static Future<Response> postData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

    var mainHeaders = {
      'Content-Type': 'application/json',
      if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
      'Accept-Language': languageCode,
      'X-Timezone-Offset': timezoneOffsetMinutes,
    };
    try {
      _logRequest('POST', uri, headers ?? mainHeaders, body);

      http.Response response = await client
          .post(
            Uri.parse(ApiUrl.baseUrl + uri),
            body: body,
            headers: headers ?? mainHeaders,
          )
          .timeout(const Duration(seconds: timeoutInSeconds));
      _logResponse(response.statusCode, uri, response.body);
      return handleResponse(response, uri);
    } catch (e) {
      _logError(uri, e);

      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  static Future<Response> postMultipartData(
      String uri, Map<String, String> body,
      {List<MultipartBody>? multipartBody,
      String requestType = "POST",
      Map<String, String>? headers}) async {
    try {
      bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

      var mainHeaders = {
        'Accept': 'application/json',
        if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
        'Accept-Language': languageCode,
        'X-Timezone-Offset': timezoneOffsetMinutes,
      };

      _logRequest(requestType, uri, headers ?? mainHeaders,
          '$body with ${multipartBody?.length} picture');

      var request =
          http.MultipartRequest(requestType, Uri.parse(ApiUrl.baseUrl + uri));
      request.fields.addAll(body);

      if (multipartBody != null && multipartBody.isNotEmpty) {
        for (var element in multipartBody) {
          if (element.file.existsSync()) {
            _safeLog("path : ${element.file.path}", tag: 'Multipart');
            var mimeType = lookupMimeType(element.file.path) ?? 'image/jpeg';
            _safeLog("MimeType================$mimeType", tag: 'Multipart');
            var multipartImg = await http.MultipartFile.fromPath(
              element.key,
              element.file.path,
              contentType: MediaType.parse(mimeType),
            );
            request.files.add(multipartImg);
          } else {
            _safeLog("Skipping non-existent local file: ${element.file.path}",
                tag: 'Multipart');
          }
        }
      }

      request.headers.addAll(mainHeaders);
      http.StreamedResponse response = await request.send();
      final content = await response.stream.bytesToString();
      _logResponse(response.statusCode, uri, content);

      dynamic bodyData;
      try {
        bodyData = jsonDecode(content);
      } catch (e) {
        bodyData = content;
      }

      String? statusText = noInternetMessage;
      if (response.statusCode != 200 &&
          bodyData is Map &&
          bodyData["message"] != null) {
        statusText = bodyData["message"].toString();
      }

      final res = Response(
          statusCode: response.statusCode,
          statusText: statusText,
          body: bodyData);

      if (ApiChecker.isTokenExpired(res, uri: uri)) {
        ApiChecker.handleLogout();
      }

      return res;
    } catch (e) {
      _logError(uri, e);

      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  static Future<Response> patch({
    required String url,
    required Map<String, String> body,
    File? file, // Optional file
    String fileKey = 'file', // Default file field key
    Map<String, String>? headers,
  }) async {
    try {
      // Bearer token setup
      String? bearerToken =
          await SharePrefsHelper.getString(AppConstants.bearerToken);
      var defaultHeaders = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $bearerToken',
        'Accept-Language': languageCode,
        'X-Timezone-Offset': timezoneOffsetMinutes,
      };

      // Merge default headers with custom headers
      var requestHeaders = {...defaultHeaders, if (headers != null) ...headers};

      _logRequest('PATCH (Multipart)', url, requestHeaders,
          '$body with file: ${file?.path}');

      // Create Multipart Request
      var request =
          http.MultipartRequest('PATCH', Uri.parse(ApiUrl.baseUrl + url));
      request.fields.addAll(body);
      request.headers.addAll(requestHeaders);

      // Add file if provided
      if (file != null && file.existsSync()) {
        var mimeType = lookupMimeType(file.path);
        if (mimeType != null) {
          var multipartFile = await http.MultipartFile.fromPath(
            fileKey,
            file.path,
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(multipartFile);
        }
      }

      // Send Request
      var response = await request.send();
      final responseBody = await response.stream.bytesToString();
      _logResponse(response.statusCode, url, responseBody);

      dynamic bodyData;
      try {
        bodyData = jsonDecode(responseBody);
      } catch (e) {
        bodyData = responseBody;
      }

      String? statusText = response.statusCode == 200 ? "success" : "error";
      if (response.statusCode != 200 &&
          bodyData is Map &&
          bodyData["message"] != null) {
        statusText = bodyData["message"].toString();
      }

      final res = Response(
        statusCode: response.statusCode,
        body: bodyData,
        statusText: statusText,
      );

      if (ApiChecker.isTokenExpired(res, uri: url)) {
        ApiChecker.handleLogout();
      }

      return res;
    } catch (e) {
      _logError(url, e);
      return Response(
        statusCode: 500,
        statusText: e.toString(),
      );
    }
  }

  ///=============================Put data===================

  Future<Response> putData(String uri, dynamic body,
      {Map<String, String>? headers}) async {
    bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

    var mainHeaders = {
      'Content-Type': 'application/x-www-form-urlencoded',
      if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
      'Accept-Language': languageCode,
      'X-Timezone-Offset': timezoneOffsetMinutes,
    };
    try {
      _logRequest('PUT', uri, headers ?? mainHeaders, body);

      http.Response response = await http
          .put(
            Uri.parse(ApiUrl.baseUrl + uri),
            body: jsonEncode(body),
            headers: headers ?? mainHeaders,
          )
          .timeout(const Duration(seconds: timeoutInSeconds));
      _logResponse(response.statusCode, uri, response.body);
      return handleResponse(response, uri);
    } catch (e) {
      _logError(uri, e);
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  static Future<Response> patchMultipartData(String uri, dynamic body,
      {List<MultipartBody>? multipartBody,
      bool haveImage = true,
      Map<String, String>? headers}) async {
    try {
      bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

      var mainHeaders = {
        'Accept': 'application/json',
        if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
        'Accept-Language': languageCode,
        'X-Timezone-Offset': timezoneOffsetMinutes,
      };

      _logRequest('PATCH (Multipart)', uri, headers ?? mainHeaders,
          '$body with ${multipartBody?.length} pictures');

      var request =
          http.MultipartRequest('PATCH', Uri.parse(ApiUrl.baseUrl + uri));
      request.fields.addAll(body);

      if (haveImage && multipartBody != null && multipartBody.isNotEmpty) {
        for (var element in multipartBody) {
          if (element.file.existsSync()) {
            _safeLog("path : ${element.file.path}", tag: 'Multipart');
            var mimeType = lookupMimeType(element.file.path) ?? 'image/jpeg';
            _safeLog("MimeType================$mimeType", tag: 'Multipart');
            var multipartImg = await http.MultipartFile.fromPath(
              element.key,
              element.file.path,
              contentType: MediaType.parse(mimeType),
            );
            request.files.add(multipartImg);
          } else {
            _safeLog("Skipping non-existent local file: ${element.file.path}",
                tag: 'Multipart');
          }
        }
      }

      request.headers.addAll(mainHeaders);
      http.StreamedResponse response = await request.send();
      final content = await response.stream.bytesToString();
      _logResponse(response.statusCode, uri, content);

      dynamic bodyData;
      try {
        bodyData = jsonDecode(content);
      } catch (e) {
        bodyData = content;
      }

      String? statusText = "somethingWentWrong";
      if (response.statusCode != 200 &&
          bodyData is Map &&
          bodyData["message"] != null) {
        statusText = bodyData["message"].toString();
      }

      final res = Response(
          statusCode: response.statusCode,
          statusText: statusText,
          body: bodyData);

      if (ApiChecker.isTokenExpired(res, uri: uri)) {
        ApiChecker.handleLogout();
      }

      return res;
    } catch (e) {
      _logError(uri, e);

      return const Response(statusCode: 1, statusText: "somethingWentWrong");
    }
  }

  static Future<Response> deleteData(String uri,
      {Map<String, String>? headers, dynamic body}) async {
    bearerToken = await SharePrefsHelper.getString(AppConstants.bearerToken);

    var mainHeaders = {
      'Content-Type': 'application/json',
      if (bearerToken.isNotEmpty) 'Authorization': bearerToken,
      'Accept-Language': languageCode,
      'X-Timezone-Offset': timezoneOffsetMinutes,
    };
    try {
      _logRequest('DELETE', uri, headers ?? mainHeaders, body);

      http.Response response = await http
          .delete(Uri.parse(ApiUrl.baseUrl + uri),
              headers: headers ?? mainHeaders, body: body)
          .timeout(const Duration(seconds: timeoutInSeconds));
      _logResponse(response.statusCode, uri, response.body);
      return handleResponse(response, uri);
    } catch (e) {
      _logError(uri, e);
      return const Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  static Response handleResponse(http.Response response, String uri) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (e) {
      _logError(uri, 'Error decoding JSON: $e');
    }
    Response response0 = Response(
      body: body ?? response.body,
      bodyString: response.body.toString(),
      request: Request(
          headers: response.request!.headers,
          method: response.request!.method,
          url: response.request!.url),
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );

    if (response0.statusCode != 200 &&
        response0.body != null &&
        response0.body is! String) {
      ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
      response0 = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText: errorResponse.message);
    } else if (response0.statusCode != 200 && response0.body == null) {
      response0 = const Response(statusCode: 0, statusText: noInternetMessage);
    }

    _safeLog(
      _maskResponseBody(
        const JsonEncoder.withIndent('  ').convert(jsonDecode(response.body)),
      ),
      tag: '📡 handleResponse [${response.statusCode}]',
    );

    if (ApiChecker.isTokenExpired(response0, uri: uri)) {
      ApiChecker.handleLogout();
    }

    return response0;
  }

  static Map<String, String> _maskHeaders(Map<String, String> headers) {
    var masked = Map<String, String>.from(headers);
    if (masked.containsKey('Authorization')) {
      masked['Authorization'] = '[MASKED]';
    }
    return masked;
  }
}

class MultipartBody {
  String key;
  File file;

  MultipartBody(this.key, this.file);
}

class MultipartListBody {
  String key;
  String value;

  MultipartListBody(this.key, this.value);
}
