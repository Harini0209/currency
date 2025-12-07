// lib/providers/currency_provider.dart
// lib/providers/currency_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../generated/openapi/lib/api.dart'; // Make sure this points to your api.dart file

// Conversion parameters
class ConversionParams {
  final String baseCurrency;
  final String targetCurrency;

  ConversionParams({
    required this.baseCurrency,
    required this.targetCurrency,
  });
}

// Provide your API instance
final apiClientProvider = Provider<DefaultApi>((ref) {
  return DefaultApi(
    baseUrl: "https://v6.exchangerate-api.com/v6/bd0acd989762b6ab8155d6e3",
  );
});

// Provider for currency conversion
final conversionProvider =
    FutureProvider.family<double, ConversionParams>((ref, params) async {
  final api = ref.read(apiClientProvider);

  // Call API using correct parameter name
  final response = await api.getLatestRates(params.baseCurrency);

  // Ensure the value is a double
  return (response?.conversionRates[params.targetCurrency] ?? 0.0).toDouble();
});
