import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:pokedex/core/failures.dart';

/// Thin HTTP client for PokeAPI v2 (REST) and its GraphQL endpoint. Returns
/// raw JSON text and translates transport and status errors into
/// [AppFailure]s. Caching lives in the repository, not here.
class PokeApiClient {
  PokeApiClient(
    this._http, {
    Uri? baseUri,
    Uri? graphqlUri,
    this.timeout = const Duration(seconds: 15),
  }) : _baseUri = baseUri ?? Uri.parse('https://pokeapi.co/api/v2/'),
       _graphqlUri = graphqlUri ?? Uri.parse('https://graphql.pokeapi.co/v1beta2');

  final http.Client _http;
  final Uri _baseUri;
  final Uri _graphqlUri;
  final Duration timeout;

  /// Fetches [path] relative to the API root, e.g. `pokemon/25`.
  Future<String> get(String path) => _send(path, () => _http.get(_baseUri.resolve(path)));

  /// Runs a GraphQL [query]. Used where REST would need one request per
  /// Pokémon, such as base stats for the whole Pokédex.
  Future<String> graphql(String query) => _send(
    'graphql',
    () => _http.post(
      _graphqlUri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'query': query}),
    ),
  );

  Future<String> _send(String path, Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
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
