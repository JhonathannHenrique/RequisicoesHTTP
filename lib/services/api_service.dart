import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/address_model.dart';
import '../models/pokemon_model.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  NetworkException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class NoInternetException extends NetworkException {
  NoInternetException() : super('Sem conexão com a internet. Verifique seu Wi-Fi ou dados móveis e tente novamente.');
}

class RequestTimeoutException extends NetworkException {
  RequestTimeoutException() : super('O tempo de resposta do servidor expirou (Timeout). Tente novamente mais tarde.');
}

class HttpException extends NetworkException {
  HttpException(int statusCode) : super('Erro no servidor: Código HTTP $statusCode.', statusCode: statusCode);
}

class AddressNotFoundException extends NetworkException {
  AddressNotFoundException() : super('O CEP informado não existe em nossa base de dados.');
}

class PokemonNotFoundException extends NetworkException {
  PokemonNotFoundException() : super('Pokémon não encontrado. Verifique a ortografia do nome ou o ID.');
}

class ApiService {
  static const int _timeoutSeconds = 10;

  Future<AddressModel> fetchAddress(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanCep.length != 8) {
      throw NetworkException('CEP inválido. Deve conter exatamente 8 dígitos numéricos.');
    }

    final url = Uri.parse('https://viacep.com.br/ws/$cleanCep/json/');

    try {
      final response = await http.get(url).timeout(Duration(seconds: _timeoutSeconds));

      if (response.statusCode != 200) {
        throw HttpException(response.statusCode);
      }

      final data = jsonDecode(response.body);

      if (data is Map && (data['erro'] == true || data['erro'] == 'true')) {
        throw AddressNotFoundException();
      }

      return AddressModel.fromJson(data);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw RequestTimeoutException();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Erro inesperado ao buscar CEP: $e');
    }
  }

  Future<PokemonModel> fetchPokemon(String nameOrId) async {
    final cleanQuery = nameOrId.trim().toLowerCase();
    if (cleanQuery.isEmpty) {
      throw NetworkException('Por favor, informe o nome ou ID do Pokémon para buscar.');
    }

    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$cleanQuery');

    try {
      final response = await http.get(url).timeout(Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 404) {
        throw PokemonNotFoundException();
      } else if (response.statusCode != 200) {
        throw HttpException(response.statusCode);
      }

      final data = jsonDecode(response.body);
      return PokemonModel.fromJson(data);
    } on SocketException {
      throw NoInternetException();
    } on TimeoutException {
      throw RequestTimeoutException();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Erro inesperado ao buscar Pokémon: $e');
    }
  }
}
