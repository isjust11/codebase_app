import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:codebase_app/core/network/network.dart';
import 'package:codebase_app/core/storage/shared_preference.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/core/navigation/navigation_service.dart';
import 'package:go_router/go_router.dart';

class Network {
  static const int DEFAULT_TIMEOUT = 30000;
  static final BaseOptions options = BaseOptions(
    connectTimeout: DEFAULT_TIMEOUT,
    receiveTimeout: DEFAULT_TIMEOUT,
    sendTimeout: DEFAULT_TIMEOUT,
    baseUrl: ApiConstant.apiHost,
  );

  static final Dio _dio = Dio(options);
  static bool _initialized = false;
  static bool _isRefreshing = false;
  static final List<RequestOptions> _requestQueue = [];
  static Completer<bool>? _refreshCompleter;

  static Network? _instance;

  Network._internal() {
    if (_initialized) return;
    _initialized = true;

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(responseBody: true, requestHeader: true),
      );
    }
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions options, RequestInterceptorHandler handler) async {
              final String token = await SharedPreferenceUtil.getAccessToken();
              if (token.isNotEmpty) {
                options.headers["Authorization"] = "Bearer $token";
              }
              return handler.next(options);
            },
        onError: (DioError error, ErrorInterceptorHandler handler) async {
          if (error.response?.statusCode == 401) {
            if (_isRefreshing) {
              _requestQueue.add(error.requestOptions);
              final bool refreshSuccess =
                  await _refreshCompleter?.future ?? false;
              if (refreshSuccess) {
                try {
                  final String newToken =
                      await SharedPreferenceUtil.getAccessToken();
                  error.requestOptions.headers["Authorization"] =
                      "Bearer $newToken";

                  final Dio retryDio = Dio(options);
                  final Response response = await retryDio.fetch(
                    error.requestOptions,
                  );
                  return handler.resolve(response);
                } catch (retryError) {
                  if (kDebugMode) {
                    print('Retry request failed: $retryError');
                  }
                  return handler.next(error);
                }
              } else {
                return handler.next(error);
              }
            }

            final bool refreshSuccess = await _refreshToken();

            if (refreshSuccess) {
              try {
                final String newToken =
                    await SharedPreferenceUtil.getAccessToken();
                error.requestOptions.headers["Authorization"] =
                    "Bearer $newToken";

                final Dio retryDio = Dio(options);
                final Response response = await retryDio.fetch(
                  error.requestOptions,
                );
                return handler.resolve(response);
              } catch (retryError) {
                if (kDebugMode) {
                  print('Retry request failed: $retryError');
                }
                return handler.next(error);
              }
            } else {
              _forceLogout();
              return handler.next(error);
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// True singleton — interceptors registered once.
  static Network instance() {
    return _instance ??= Network._internal();
  }

  Dio get dio => _dio;

  // todo: get
  Future<ApiResponse> get({
    required String url,
    Map<String, dynamic>? params,
  }) async {
    try {
      final Response response = await _dio.get(
        url,
        queryParameters: BaseParamRequest.request(params),
        options: Options(responseType: ResponseType.json),
      );
      return _apiResponse(response);
    } on DioError catch (e) {
      if (kDebugMode) {
        print("DioError GET: ${e.toString()}");
      }
      return getError(e);
    }
  }

  // todo: post
  Future<ApiResponse> post({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic> params = const {},
    String contentType = Headers.jsonContentType,
  }) async {
    try {
      final Response response = await _dio.post(
        url,
        data: BaseParamRequest.request(body),
        queryParameters: params,
        options: Options(
          responseType: ResponseType.json,
          contentType: contentType,
        ),
      );
      return _apiResponse(response);
    } on DioError catch (e) {
      if (kDebugMode) {
        print("DioError POST: ${e.toString()}");
      }
      return getError(e);
    }
  }

  // todo: put
  Future<ApiResponse> put({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic> params = const {},
    String contentType = Headers.jsonContentType,
  }) async {
    try {
      final Response response = await _dio.put(
        url,
        data: BaseParamRequest.request(body),
        queryParameters: params,
        options: Options(
          responseType: ResponseType.json,
          contentType: contentType,
        ),
      );
      return _apiResponse(response);
    } on DioError catch (e) {
      if (kDebugMode) {
        print("DioError PUT: ${e.toString()}");
      }
      return getError(e);
    }
  }

  // todo: delete
  Future<ApiResponse> delete({
    required String url,
    Map<String, dynamic>? body,
    Map<String, dynamic> params = const {},
    String contentType = Headers.jsonContentType,
  }) async {
    try {
      final Response response = await _dio.delete(
        url,
        data: BaseParamRequest.request(body),
        queryParameters: params,
        options: Options(
          responseType: ResponseType.json,
          contentType: contentType,
        ),
      );
      return _apiResponse(response);
    } on DioError catch (e) {
      if (kDebugMode) {
        print("DioError DELETE: ${e.toString()}");
      }
      return getError(e);
    }
  }

  // todo: upload file
  Future<ApiResponse> upload({required String url, required File file}) async {
    try {
      final FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      });
      final Response response = await _dio.post(url, data: formData);
      return _apiResponse(response);
    } on DioError catch (e) {
      if (kDebugMode) {
        print("DioError UPLOAD: ${e.toString()}");
      }
      return getError(e);
    }
  }

  // todo: handle error
  ApiResponse getError(DioError e) {
    switch (e.type) {
      case DioErrorType.cancel:
        return ApiResponse.error("Request cancelled");
      case DioErrorType.connectTimeout:
        return ApiResponse.error(
          "Connection timeout - check network connection",
        );
      case DioErrorType.receiveTimeout:
        return ApiResponse.error("Receive timeout - server response too slow");
      case DioErrorType.sendTimeout:
        return ApiResponse.error("Send timeout - check network speed");
      case DioErrorType.other:
        if (e.message.contains('SocketException') ||
            e.message.contains('Network is unreachable') ||
            e.message.contains('No route to host')) {
          return ApiResponse.error(
            "Network error - check internet connection and API URL",
          );
        }
        return ApiResponse.error("Network error: ${e.message}");
      default:
        return ApiResponse.error(
          e.response?.data["message"] ?? e.message,
          data: _getDataReplace(e.response?.data),
          code: e.response?.statusCode,
        );
    }
  }

  // todo: get api response
  ApiResponse _apiResponse(Response response) {
    return ApiResponse.success(
      data: response.data,
      code: response.statusCode,
      status: response.statusCode,
      message: response.statusMessage ?? "",
    );
  }

  // todo: refresh token
  Future<bool> _refreshToken() async {
    if (_isRefreshing) {
      return await _refreshCompleter?.future ?? false;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<bool>();

    try {
      final String refreshToken = await SharedPreferenceUtil.getRefreshToken();
      if (refreshToken.isEmpty) {
        _forceLogout();
        _refreshCompleter!.complete(false);
        return false;
      }

      final Dio refreshDio = Dio(options);
      final Response response = await refreshDio.post(
        ApiConstant.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(responseType: ResponseType.json),
      );

      final data = response.data;
      final String newAccessToken = data['accessToken'] ?? '';
      final String newRefreshToken = data['refreshToken'] ?? '';
      if (newAccessToken.isEmpty || newRefreshToken.isEmpty) {
        _forceLogout();
        _refreshCompleter!.complete(false);
        return false;
      }

      await SharedPreferenceUtil.saveAccessToken(newAccessToken);
      await SharedPreferenceUtil.saveRefreshToken(newRefreshToken);

      _processRequestQueue();

      _refreshCompleter!.complete(true);
      return true;
    } catch (err) {
      if (kDebugMode) {
        print('Refresh token failed: $err');
      }
      _forceLogout();
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _isRefreshing = false;
      _refreshCompleter = null;
    }
  }

  // todo: process request queue
  Future<void> _processRequestQueue() async {
    final List<RequestOptions> queue = List.from(_requestQueue);
    _requestQueue.clear();

    for (final requestOptions in queue) {
      try {
        final String newToken = await SharedPreferenceUtil.getAccessToken();
        requestOptions.headers["Authorization"] = "Bearer $newToken";
        await _dio.fetch(requestOptions);
        if (kDebugMode) {
          print('Request retry successful for: ${requestOptions.path}');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Retry request failed for ${requestOptions.path}: $e');
        }
      }
    }
  }

  // todo: force logout
  Future<void> _forceLogout() async {
    await SharedPreferenceUtil.clearData();
    final ctx = NavigationService.instance.navigatorKey.currentContext;
    if (ctx != null) {
      GoRouter.of(ctx).go(AppRoutes.login);
    }
  }

  // todo: get data replace
  dynamic _getDataReplace(dynamic data) {
    if (data is String) {
      return data.replaceAll("loi:", "").replaceAll(":loi", "").trim();
    }
    return data;
  }
}
