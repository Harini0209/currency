import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:country_icons/country_icons.dart';

/// 💰 Shared provider for current balance
final balanceProvider = StateProvider<double>((ref) => 42982.00);

/// 🧾 Transaction History Provider
final transactionHistoryProvider =
    StateProvider<List<Map<String, dynamic>>>((ref) => []);

/// 💱 Conversion API provider (UPDATED)
final conversionProvider =
    FutureProvider.family<double, ConversionParams>((ref, params) async {
  // NEW API: Works for ALL currencies
  final url =
      Uri.parse('https://open.er-api.com/v6/latest/${params.baseCurrency}');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data['result'] != 'success') {
      throw Exception('API returned error: ${data['error-type']}');
    }

    final rate = data['rates'][params.targetCurrency];

    if (rate != null) return (rate as num).toDouble();

    throw Exception('Currency not found in API');
  } else {
    throw Exception('Failed to load conversion rate');
  }
});

class ConversionParams {
  final String baseCurrency;
  final String targetCurrency;
  const ConversionParams({
    required this.baseCurrency,
    required this.targetCurrency,
  });
}

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Currency Converter',
      theme: ThemeData(fontFamily: 'Poppins'),
      home: const HomeScreen(),
    );
  }
}

class Currency {
  final String code;
  final String country;
  final String name;
  Currency({required this.code, required this.country, required this.name});
}

// 🌈 Gradient Background
class _GradientBackground extends StatelessWidget {
  final Widget child;
  const _GradientBackground({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient:
            LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE1BEE7)]),
      ),
      child: child,
    );
  }
}

/// 🔹 Glass Card Reusable Widget
Widget _glassCard(BuildContext context,
    {required IconData icon, required String title, required Widget child}) {
  return Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 20),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// 🔹 Home Screen
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController searchFromController = TextEditingController();
  final TextEditingController searchToController = TextEditingController();

  String baseCurrency = 'USD';
  String targetCurrency = 'INR';
  double? convertedAmount;
  bool isLoading = false;

  late List<Currency> filteredFromCurrencies;
  late List<Currency> filteredToCurrencies;

  final List<Currency> currencies = [
    Currency(code: 'AED', country: 'ae', name: 'United Arab Emirates Dirham'),
    Currency(code: 'AFN', country: 'af', name: 'Afghan Afghani'),
    Currency(code: 'ALL', country: 'al', name: 'Albanian Lek'),
    Currency(code: 'AMD', country: 'am', name: 'Armenian Dram'),
    Currency(code: 'ANG', country: 'nl', name: 'Netherlands Antillean Guilder'),
    Currency(code: 'AOA', country: 'ao', name: 'Angolan Kwanza'),
    Currency(code: 'ARS', country: 'ar', name: 'Argentine Peso'),
    Currency(code: 'AUD', country: 'au', name: 'Australian Dollar'),
    Currency(code: 'AWG', country: 'aw', name: 'Aruban Florin'),
    Currency(code: 'AZN', country: 'az', name: 'Azerbaijani Manat'),
    Currency(code: 'BAM', country: 'ba',name: 'Bosnia-Herzegovina Convertible Mark'),
    Currency(code: 'BBD', country: 'bb', name: 'Barbadian Dollar'),
    Currency(code: 'BDT', country: 'bd', name: 'Bangladeshi Taka'),
    Currency(code: 'BGN', country: 'bg', name: 'Bulgarian Lev'),
    Currency(code: 'BHD', country: 'bh', name: 'Bahraini Dinar'),
    Currency(code: 'BMD', country: 'bm', name: 'Bermudian Dollar'),
    Currency(code: 'BND', country: 'bn', name: 'Brunei Dollar'),
    Currency(code: 'BOB', country: 'bo', name: 'Bolivian Boliviano'),
    Currency(code: 'BRL', country: 'br', name: 'Brazilian Real'),
    Currency(code: 'BSD', country: 'bs', name: 'Bahamian Dollar'),
    Currency(code: 'BTN', country: 'bt', name: 'Bhutanese Ngultrum'),
    Currency(code: 'BWP', country: 'bw', name: 'Botswana Pula'),
    Currency(code: 'BYN', country: 'by', name: 'Belarusian Ruble'),
    Currency(code: 'BZD', country: 'bz', name: 'Belize Dollar'),
    Currency(code: 'CAD', country: 'ca', name: 'Canadian Dollar'),
    Currency(code: 'CHF', country: 'ch', name: 'Swiss Franc'),
    Currency(code: 'CLP', country: 'cl', name: 'Chilean Peso'),
    Currency(code: 'CNY', country: 'cn', name: 'Chinese Yuan'),
    Currency(code: 'COP', country: 'co', name: 'Colombian Peso'),
    Currency(code: 'CRC', country: 'cr', name: 'Costa Rican Colón'),
    Currency(code: 'CUP', country: 'cu', name: 'Cuban Peso'),
    Currency(code: 'CVE', country: 'cv', name: 'Cape Verdean Escudo'),
    Currency(code: 'CZK', country: 'cz', name: 'Czech Koruna'),
    Currency(code: 'DJF', country: 'dj', name: 'Djiboutian Franc'),
    Currency(code: 'DKK', country: 'dk', name: 'Danish Krone'),
    Currency(code: 'DOP', country: 'do', name: 'Dominican Peso'),
    Currency(code: 'DZD', country: 'dz', name: 'Algerian Dinar'),
    Currency(code: 'EGP', country: 'eg', name: 'Egyptian Pound'),
    Currency(code: 'ERN', country: 'er', name: 'Eritrean Nakfa'),
    Currency(code: 'ETB', country: 'et', name: 'Ethiopian Birr'),
    Currency(code: 'EUR', country: 'eu', name: 'Euro'),
    Currency(code: 'FJD', country: 'fj', name: 'Fijian Dollar'),
    Currency(code: 'FKP', country: 'fk', name: 'Falkland Islands Pound'),
    Currency(code: 'GBP', country: 'gb', name: 'British Pound Sterling'),
    Currency(code: 'GEL', country: 'ge', name: 'Georgian Lari'),
    Currency(code: 'GHS', country: 'gh', name: 'Ghanaian Cedi'),
    Currency(code: 'GIP', country: 'gi', name: 'Gibraltar Pound'),
    Currency(code: 'GMD', country: 'gm', name: 'Gambian Dalasi'),
    Currency(code: 'GNF', country: 'gn', name: 'Guinean Franc'),
    Currency(code: 'GTQ', country: 'gt', name: 'Guatemalan Quetzal'),
    Currency(code: 'GYD', country: 'gy', name: 'Guyanese Dollar'),
    Currency(code: 'HKD', country: 'hk', name: 'Hong Kong Dollar'),
    Currency(code: 'HNL', country: 'hn', name: 'Honduran Lempira'),
    Currency(code: 'HRK', country: 'hr', name: 'Croatian Kuna'),
    Currency(code: 'HTG', country: 'ht', name: 'Haitian Gourde'),
    Currency(code: 'HUF', country: 'hu', name: 'Hungarian Forint'),
    Currency(code: 'IDR', country: 'id', name: 'Indonesian Rupiah'),
    Currency(code: 'ILS', country: 'il', name: 'Israeli New Shekel'),
    Currency(code: 'INR', country: 'in', name: 'Indian Rupee'),
    Currency(code: 'IQD', country: 'iq', name: 'Iraqi Dinar'),
    Currency(code: 'IRR', country: 'ir', name: 'Iranian Rial'),
    Currency(code: 'ISK', country: 'is', name: 'Icelandic Króna'),
    Currency(code: 'JMD', country: 'jm', name: 'Jamaican Dollar'),
    Currency(code: 'JOD', country: 'jo', name: 'Jordanian Dinar'),
    Currency(code: 'JPY', country: 'jp', name: 'Japanese Yen'),
    Currency(code: 'KES', country: 'ke', name: 'Kenyan Shilling'),
    Currency(code: 'KGS', country: 'kg', name: 'Kyrgyzstani Som'),
    Currency(code: 'KHR', country: 'kh', name: 'Cambodian Riel'),
    Currency(code: 'KMF', country: 'km', name: 'Comorian Franc'),
    Currency(code: 'KRW', country: 'kr', name: 'South Korean Won'),
    Currency(code: 'KWD', country: 'kw', name: 'Kuwaiti Dinar'),
    Currency(code: 'KYD', country: 'ky', name: 'Cayman Islands Dollar'),
    Currency(code: 'KZT', country: 'kz', name: 'Kazakhstani Tenge'),
    Currency(code: 'LAK', country: 'la', name: 'Lao Kip'),
    Currency(code: 'LBP', country: 'lb', name: 'Lebanese Pound'),
    Currency(code: 'LKR', country: 'lk', name: 'Sri Lankan Rupee'),
    Currency(code: 'LYD', country: 'ly', name: 'Libyan Dinar'),
    Currency(code: 'MAD', country: 'ma', name: 'Moroccan Dirham'),
    Currency(code: 'MDL', country: 'md', name: 'Moldovan Leu'),
    Currency(code: 'MGA', country: 'mg', name: 'Malagasy Ariary'),
    Currency(code: 'MKD', country: 'mk', name: 'Macedonian Denar'),
    Currency(code: 'MMK', country: 'mm', name: 'Myanmar Kyat'),
    Currency(code: 'MNT', country: 'mn', name: 'Mongolian Tugrik'),
    Currency(code: 'MOP', country: 'mo', name: 'Macanese Pataca'),
    Currency(code: 'MRU', country: 'mr', name: 'Mauritanian Ouguiya'),
    Currency(code: 'MUR', country: 'mu', name: 'Mauritian Rupee'),
    Currency(code: 'MVR', country: 'mv', name: 'Maldivian Rufiyaa'),
    Currency(code: 'MWK', country: 'mw', name: 'Malawian Kwacha'),
    Currency(code: 'MXN', country: 'mx', name: 'Mexican Peso'),
    Currency(code: 'MYR', country: 'my', name: 'Malaysian Ringgit'),
    Currency(code: 'MZN', country: 'mz', name: 'Mozambican Metical'),
    Currency(code: 'NAD', country: 'na', name: 'Namibian Dollar'),
    Currency(code: 'NGN', country: 'ng', name: 'Nigerian Naira'),
    Currency(code: 'NIO', country: 'ni', name: 'Nicaraguan Córdoba'),
    Currency(code: 'NOK', country: 'no', name: 'Norwegian Krone'),
    Currency(code: 'NPR', country: 'np', name: 'Nepalese Rupee'),
    Currency(code: 'NZD', country: 'nz', name: 'New Zealand Dollar'),
    Currency(code: 'OMR', country: 'om', name: 'Omani Rial'),
    Currency(code: 'PAB', country: 'pa', name: 'Panamanian Balboa'),
    Currency(code: 'PEN', country: 'pe', name: 'Peruvian Sol'),
    Currency(code: 'PGK', country: 'pg', name: 'Papua New Guinean Kina'),
    Currency(code: 'PHP', country: 'ph', name: 'Philippine Peso'),
    Currency(code: 'PKR', country: 'pk', name: 'Pakistani Rupee'),
    Currency(code: 'PLN', country: 'pl', name: 'Polish Zloty'),
    Currency(code: 'PYG', country: 'py', name: 'Paraguayan Guarani'),
    Currency(code: 'QAR', country: 'qa', name: 'Qatari Riyal'),
    Currency(code: 'RON', country: 'ro', name: 'Romanian Leu'),
    Currency(code: 'RSD', country: 'rs', name: 'Serbian Dinar'),
    Currency(code: 'RUB', country: 'ru', name: 'Russian Ruble'),
    Currency(code: 'RWF', country: 'rw', name: 'Rwandan Franc'),
    Currency(code: 'SAR', country: 'sa', name: 'Saudi Riyal'),
    Currency(code: 'SBD', country: 'sb', name: 'Solomon Islands Dollar'),
    Currency(code: 'SCR', country: 'sc', name: 'Seychellois Rupee'),
    Currency(code: 'SDG', country: 'sd', name: 'Sudanese Pound'),
    Currency(code: 'SEK', country: 'se', name: 'Swedish Krona'),
    Currency(code: 'SGD', country: 'sg', name: 'Singapore Dollar'),
    Currency(code: 'SHP', country: 'sh', name: 'Saint Helena Pound'),
    Currency(code: 'SLL', country: 'sl', name: 'Sierra Leonean Leone'),
    Currency(code: 'SOS', country: 'so', name: 'Somali Shilling'),
    Currency(code: 'SRD', country: 'sr', name: 'Surinamese Dollar'),
    Currency(code: 'STN', country: 'st', name: 'São Tomé and Príncipe Dobra'),
    Currency(code: 'SVC', country: 'sv', name: 'Salvadoran Colón'),
    Currency(code: 'SZL', country: 'sz', name: 'Swazi Lilangeni'),
    Currency(code: 'THB', country: 'th', name: 'Thai Baht'),
    Currency(code: 'TJS', country: 'tj', name: 'Tajikistani Somoni'),
    Currency(code: 'TMT', country: 'tm', name: 'Turkmenistan Manat'),
    Currency(code: 'TND', country: 'tn', name: 'Tunisian Dinar'),
    Currency(code: 'TOP', country: 'to', name: 'Tongan Paʻanga'),
    Currency(code: 'TRY', country: 'tr', name: 'Turkish Lira'),
    Currency(code: 'TTD', country: 'tt', name: 'Trinidad and Tobago Dollar'),
    Currency(code: 'TWD', country: 'tw', name: 'New Taiwan Dollar'),
    Currency(code: 'TZS', country: 'tz', name: 'Tanzanian Shilling'),
    Currency(code: 'UAH', country: 'ua', name: 'Ukrainian Hryvnia'),
    Currency(code: 'UGX', country: 'ug', name: 'Ugandan Shilling'),
    Currency(code: 'USD', country: 'us', name: 'United States Dollar'),
    Currency(code: 'UYU', country: 'uy', name: 'Uruguayan Peso'),
    Currency(code: 'UZS', country: 'uz', name: 'Uzbekistani Som'),
    Currency(code: 'VEF', country: 've', name: 'Venezuelan Bolívar'),
    Currency(code: 'VND', country: 'vn', name: 'Vietnamese Dong'),
    Currency(code: 'VUV', country: 'vu', name: 'Vanuatu Vatu'),
    Currency(code: 'WST', country: 'ws', name: 'Samoan Tala'),
    Currency(code: 'XAF', country: 'cm', name: 'CFA Franc BEAC'),
    Currency(code: 'XCD', country: 'ag', name: 'East Caribbean Dollar'),
    Currency(code: 'XOF', country: 'sn', name: 'CFA Franc BCEAO'),
    Currency(code: 'XPF', country: 'pf', name: 'CFP Franc'),
    Currency(code: 'YER', country: 'ye', name: 'Yemeni Rial'),
    Currency(code: 'ZAR', country: 'za', name: 'South African Rand'),
    Currency(code: 'ZMW', country: 'zm', name: 'Zambian Kwacha'),
  ];

  @override
  void initState() {
    super.initState();
    filteredFromCurrencies = List.from(currencies);
    filteredToCurrencies = List.from(currencies);
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(balanceProvider);
    return _GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTopBalanceSection(balance),
                const SizedBox(height: 25),
                _buildGlassTextField(),
                const SizedBox(height: 20),

                // 🔹 From Search Bar
                _buildGlassSearchBar(
                  controller: searchFromController,
                  onChanged: (query) {
                    setState(() {
                      filteredFromCurrencies = currencies
                          .where((c) =>
                              c.name
                                  .toLowerCase()
                                  .contains(query.toLowerCase()) ||
                              c.code
                                  .toLowerCase()
                                  .contains(query.toLowerCase()))
                          .toList();
                    });
                  },
                  label: 'Search "From" currency...',
                ),
                const SizedBox(height: 16),

                // 🔹 From Currency Dropdown
                _buildCurrencyCard(
                  label: "From",
                  selectedCurrencyCode: baseCurrency,
                  filteredCurrencies: filteredFromCurrencies,
                  onChanged: (value) => setState(() => baseCurrency = value!),
                ),
                const SizedBox(height: 16),

                // 🔹 To Search Bar
                _buildGlassSearchBar(
                  controller: searchToController,
                  onChanged: (query) {
                    setState(() {
                      filteredToCurrencies = currencies
                          .where((c) =>
                              c.name
                                  .toLowerCase()
                                  .contains(query.toLowerCase()) ||
                              c.code
                                  .toLowerCase()
                                  .contains(query.toLowerCase()))
                          .toList();
                    });
                  },
                  label: 'Search "To" currency...',
                ),
                const SizedBox(height: 16),

                // 🔹 To Currency Dropdown
                _buildCurrencyCard(
                  label: "To",
                  selectedCurrencyCode: targetCurrency,
                  filteredCurrencies: filteredToCurrencies,
                  onChanged: (value) => setState(() => targetCurrency = value!),
                ),
                const SizedBox(height: 24),
                _buildGlassButton(),
                const SizedBox(height: 24),
                if (convertedAmount != null) _buildConvertedAmountCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSearchBar({
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    required String label,
  }) {
    return _glassContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white70),
            prefixIcon: const Icon(Icons.search, color: Colors.white70),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _glassContainer({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildTopBalanceSection(double balance) {
    return _glassContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Balance',
                style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 8),
            Text('\$${balance.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildActionIcon(Icons.swap_horiz, "Convert", () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("You're already on the Convert screen.")));
                }),
                _buildActionIcon(Icons.upload_rounded, "Transfer", () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TransferScreen()));
                }),
                _buildActionIcon(Icons.account_balance_wallet, "Deposit", () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DepositScreen()));
                }),
                _buildActionIcon(Icons.more_horiz, "More", () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MoreOptionsScreen()));
                }),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white24,
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildGlassTextField() {
    return _glassContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: const InputDecoration(
            labelText: 'Enter Amount',
            labelStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyCard({
    required String label,
    required String selectedCurrencyCode,
    required List<Currency> filteredCurrencies,
    required ValueChanged<String?> onChanged,
  }) {
    final displayCurrencies =
        filteredCurrencies.any((c) => c.code == selectedCurrencyCode)
            ? filteredCurrencies
            : [
                ...filteredCurrencies,
                currencies.firstWhere((c) => c.code == selectedCurrencyCode)
              ];

    return _glassContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Text('$label: ',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButton<String>(
                dropdownColor: Colors.deepPurple[300],
                value: selectedCurrencyCode,
                isExpanded: true,
                underline: const SizedBox(),
                items: displayCurrencies.map((c) {
                  return DropdownMenuItem(
                    value: c.code,
                    child: Row(
                      children: [
                        Image.asset(
                          'icons/flags/png/${c.country}.png',
                          package: 'country_icons',
                          width: 30,
                          height: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${c.name} (${c.code})',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7E57C2), Color(0xFFAB47BC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.6),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: isLoading ? null : _convertCurrency,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'Convert',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildConvertedAmountCard() {
    final baseName = currencies.firstWhere((c) => c.code == baseCurrency).name;
    final targetName =
        currencies.firstWhere((c) => c.code == targetCurrency).name;
    return _glassContainer(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Converted Amount',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              '${amountController.text} $baseName = ${convertedAmount!.toStringAsFixed(2)} $targetName',
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _convertCurrency() async {
    final amount = double.tryParse(amountController.text);
    if (amount == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }
    final params = ConversionParams(
        baseCurrency: baseCurrency, targetCurrency: targetCurrency);
    setState(() => isLoading = true);
    try {
      final rate = await ref.read(conversionProvider(params).future);
      setState(() {
        convertedAmount = amount * rate;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}

// 💸 Deposit Screen
class DepositScreen extends ConsumerWidget {
  const DepositScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    return _GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Deposit Funds'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: _glassCard(
          context,
          icon: Icons.account_balance_wallet,
          title: 'Deposit',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Amount', filled: true),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(controller.text);
                  if (amount != null && amount > 0) {
                    ref.read(balanceProvider.notifier).state += amount;
                    ref.read(transactionHistoryProvider.notifier).state.add({
                      'type': 'Deposit',
                      'amount': amount,
                      'time': DateTime.now()
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text('Deposit'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// 💸 Transfer Screen
class TransferScreen extends ConsumerWidget {
  const TransferScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    return _GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Transfer Money'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: _glassCard(
          context,
          icon: Icons.upload_rounded,
          title: 'Send Money',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Amount', filled: true),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(controller.text);
                  final current = ref.read(balanceProvider);
                  if (amount != null && amount > 0 && current >= amount) {
                    ref.read(balanceProvider.notifier).state -= amount;
                    ref.read(transactionHistoryProvider.notifier).state.add({
                      'type': 'Transfer',
                      'amount': amount,
                      'time': DateTime.now()
                    });
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Invalid or insufficient balance')));
                  }
                },
                child: const Text('Transfer'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ⚙ More Options Screen
class MoreOptionsScreen extends ConsumerWidget {
  const MoreOptionsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionHistoryProvider);
    return _GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('More Options'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: _glassCard(
          context,
          icon: Icons.more_horiz,
          title: 'More Actions',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                  leading: Icon(Icons.settings, color: Colors.white),
                  title:
                      Text('Settings', style: TextStyle(color: Colors.white))),
              const ListTile(
                  leading: Icon(Icons.logout, color: Colors.white),
                  title: Text('Logout', style: TextStyle(color: Colors.white))),
              const Divider(color: Colors.white54),
              const Text('Transaction History',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (transactions.isEmpty)
                const Text('No transactions yet',
                    style: TextStyle(color: Colors.white70))
              else
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final t = transactions[index];
                      return ListTile(
                        leading: Icon(
                          t['type'] == 'Deposit'
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: t['type'] == 'Deposit'
                              ? Colors.green
                              : Colors.red,
                        ),
                        title: Text(
                          '${t['type']} - \$${t['amount'].toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          t['time'].toString(),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
