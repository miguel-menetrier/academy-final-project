import 'dart:convert';

import 'package:http/http.dart' as http;

/// Remote data source for looking up Brazilian company details by CNPJ.
class CnpjRemoteDataSource {
  /// HTTP client used to perform CNPJ requests.
  final http.Client client;

  /// Creates a [CnpjRemoteDataSource] with the provided [client].
  CnpjRemoteDataSource({required this.client});

  /// Fetches company details for the given [cnpj] using BrasilAPI.
  Future<Map<String, dynamic>> fetchCompanyByCnpj(String cnpj) async {
    final cleanCnpj = cnpj.replaceAll(RegExp(r'\D'), '');

    if (cleanCnpj.length != 14) {
      throw ArgumentError('Invalid CNPJ length. Must contain 14 digits.');
    }

    final url = Uri.parse('https://brasilapi.com.br/api/cnpj/v1/$cleanCnpj');

    try {
      final response = await client.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 404) {
        throw Exception('CNPJ not found.');
      } else {
        throw Exception(
          'Failed to fetch CNPJ data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Network error or invalid response: $e');
    }
  }
}