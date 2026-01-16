// import 'package:dio/dio.dart';
// import 'package:untitled3/core/config/api_config.dart';
// import 'package:untitled3/core/storage/token_storage.dart';
//
//
// class DioService
// {
//   static final Dio dio = Dio(
//     BaseOptions(
//     baseUrl: ApiConfig.baseUrl,
//     connectTimeout: const Duration(seconds: 10),
//     receiveTimeout: const Duration(seconds: 10),
//     headers: {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     },
//   ),
// )
//   ..interceptors.add(
//     InterceptorsWrapper(
//       onRequest: (options, handler) async {
//         final token = await TokenStorage.getToken();
//
//         if (token != null) {
//           options.headers['Authorization'] = 'Bearer $token';
//         }
//
//         return handler.next(options);
//       },
//       onResponse: (response, handler) {
//         return handler.next(response);
//       },
//       onError: (error, handler) {
//         if (error.response?.statusCode == 401) {
//           // Unauthorized
//           // هون لاحقاً ممكن نعمل logout
//         }
//
//         return handler.next(error);
//       },
//     ),
//   );
// }