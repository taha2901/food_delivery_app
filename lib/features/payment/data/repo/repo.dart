// import 'package:dio/dio.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';

// class PaymentRepository {
//   PaymentRepository()
//       : _dio = Dio(BaseOptions(
//           baseUrl: 'https://api.stripe.com/v1/',
//           headers: {
//             'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET_KEY'] ?? ''}',
//             'Content-Type': 'application/x-www-form-urlencoded',
//           },
//         )) {
//     final secretKey = dotenv.env['STRIPE_SECRET_KEY'];
//     if (secretKey == null || secretKey.isEmpty) {
//       throw StateError('Missing STRIPE_SECRET_KEY in .env');
//     }
//   }

//   final Dio _dio;

//   Future<String> createCustomer({
//     required String email,
//     required String name,
//   }) async {
//     final response = await _dio.post(
//       'customers',
//       data: {
//         'email': email,
//         'name': name,
//       },
//     );
//     return response.data['id'] as String;
//   }

//   Future<Map<String, dynamic>> createPaymentIntent({
//     required int amountInCents,
//     String currency = 'usd',
//     String? customerId,
//     String? paymentMethodId,
//     bool confirm = false,
//     bool offSession = false,
//     bool setupFutureUsage = false,
//   }) async {
//     final data = {
//       'amount': amountInCents,
//       'currency': currency,
//       'payment_method_types[]': 'card',
//     };

//     if (customerId != null) {
//       data['customer'] = customerId;
//     }
//     if (paymentMethodId != null) {
//       data['payment_method'] = paymentMethodId;
//     }
//     if (confirm) {
//       data['confirm'] = 'true';
//     }
//     if (offSession) {
//       data['off_session'] = 'true';
//     }
//     if (setupFutureUsage) {
//       data['setup_future_usage'] = 'off_session';
//     }

//     final response = await _dio.post('payment_intents', data: data);
//     return Map<String, dynamic>.from(response.data as Map);
//   }

//   Future<void> attachPaymentMethod({
//     required String paymentMethodId,
//     required String customerId,
//   }) async {
//     await _dio.post(
//       'payment_methods/$paymentMethodId/attach',
//       data: {
//         'customer': customerId,
//       },
//     );
//   }
// }



import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PaymentRepository {
  PaymentRepository()
      : _dio = Dio(BaseOptions(
          baseUrl: 'https://api.stripe.com/v1/',
          headers: {
            'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET_KEY'] ?? ''}',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        )) {
    final secretKey = dotenv.env['STRIPE_SECRET_KEY'];
    if (secretKey == null || secretKey.isEmpty) {
      throw StateError('Missing STRIPE_SECRET_KEY in .env');
    }
  }

  final Dio _dio;

  /// بترجع client_secret — الـ SDK هو اللي بيعمل الـ confirm
  Future<String> createPaymentIntent({
    required int amountInCents,
    String currency = 'usd',
  }) async {
    final response = await _dio.post(
      'payment_intents',
      data: {
        'amount': amountInCents,
        'currency': currency,
        'payment_method_types[]': 'card',
      },
    );
    return response.data['client_secret'] as String;
  }
}