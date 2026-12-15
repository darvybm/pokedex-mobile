import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:pokedex/core/failures.dart';

/// Thin HTTP client for PokeAPI v2. Returns raw JSON text and translates
/// transport and status errors into [AppFailure]s. Caching lives in the
/// repository, not here.
class PokeApiClient {
  PokeApiClient(this._http, {Uri? baseUri, this.timeout = const Duration(seconds: 15)})
    : _baseUri = baseUri ?? Uri.parse('https://pokeapi.co/api/v2/');

  final http.Client _http;
  final Uri _baseUri;
  final Duration timeout;

  /// Fetches [path] relative to the API root, e.g. `pokemon/25`.
  Future<String> get(String path) async {
    final uri = _baseUri.resolve(path);
    final http.Response response;
    try {
      response = await _http.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const NetworkFailure();
    } on SocketException {
      throw const NetworkFailure();
    } on http.ClientException {
      throw const NetworkFailure();
    }

    return switch (response.statusCode) {
      200 => utf8.decode(response.bodyBytes),
      404 => throw NotFoundFailure(path),
      final code => throw ServerFailure(code),
    };
  }
}
