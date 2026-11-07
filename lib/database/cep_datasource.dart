import 'dart:convert';

import 'package:http/http.dart' as http;

class CepRemoteDataSource {
  final http.Client client;

  CepRemoteDataSource({required this.client});

  Future<Map<String, dynamic>> fetchAddressByCep(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'\D'), '');

    if (cleanCep.length != 8) {
      throw ArgumentError('Invalid CEP length. Must contain 8 digits.');
    }

    // First attempt: BrasilAPI
    try {
      final brasilApiUrl = Uri.parse(
        'https://brasilapi.com.br/api/cep/v1/$cleanCep',
      );

      final response = await client.get(brasilApiUrl);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;

        return {
          'cep': data['cep'],
          'state': data['state'],
          'city': data['city'],
          'street': data['street'] ?? '',
          'neighborhood': data['neighborhood'] ?? '',
        };
      }
    } catch (_) {
      // Try ViaCEP as fallback.
    }

    // Second attempt: ViaCEP
    try {
      final viaCepUrl = Uri.parse('https://viacep.com.br/ws/$cleanCep/json/');

      final response = await client.get(viaCepUrl);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;

        if (data['erro'] == true) {
          throw Exception('CEP not found.');
        }

        return {
          'cep': data['cep'],
          'state': data['uf'],
          'city': data['localidade'],
          'street': data['logradouro'] ?? '',
          'neighborhood': data['bairro'] ?? '',
        };
      }

      throw Exception('Failed to fetch CEP from BrasilAPI and ViaCEP.');
    } catch (e) {
      throw Exception('Network error or CEP not found: $e');
    }
  }
}
