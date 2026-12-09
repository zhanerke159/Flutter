import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Used when --dart-define=USE_FAKES=true. Never touches the network.
/// The JSON has the same shape as jsonplaceholder.typicode.com/users.
http.Client fakeClient() => MockClient((request) async {
  const headers = {'content-type': 'application/json; charset=utf-8'};

  Map<String, dynamic> user(int id, String name, String city) => {
    'id': id,
    'name': name,
    'username': name.split(' ').first.toLowerCase(),
    'email': '${name.split(' ').first.toLowerCase()}@example.com',
    'address': {
      'street': 'Main St',
      'suite': 'Apt. $id',
      'city': city,
      'zipcode': '0000$id',
      'geo': {'lat': '0', 'lng': '0'},
    },
    'phone': '+7 700 000 000$id',
    'website': 'example.com',
    'company': {
      'name': 'Fake Co',
      'catchPhrase': 'Works offline',
      'bs': 'fakes',
    },
  };

  final users = [
    user(1, 'Aigerim Test', 'Almaty'),
    user(2, 'Dauren Test', 'Astana'),
  ];

  if (request.method == 'POST') {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    return http.Response(jsonEncode({...body, 'id': 3}), 201, headers: headers);
  }

  final path = request.url.path;
  if (path == '/users') {
    return http.Response(jsonEncode(users), 200, headers: headers);
  }
  final match = RegExp(r'^/users/(\d+)$').firstMatch(path);
  if (match != null) {
    final id = int.parse(match.group(1)!);
    final found = users.where((u) => u['id'] == id);
    if (found.isNotEmpty) {
      return http.Response(jsonEncode(found.first), 200, headers: headers);
    }
  }
  return http.Response('{}', 404, headers: headers);
});
