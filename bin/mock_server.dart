import 'dart:convert';
import 'dart:io';

/// Tiny local mock API for sync testing.
/// Run: dart run bin/mock_server.dart
/// Failure mode (every POST returns 500): dart run bin/mock_server.dart --fail
Future<void> main(List<String> args) async {
  final failMode = args.contains('--fail');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  final store = <String, Map<String, dynamic>>{}; // parcelId -> parcel json

  print('Mock API on http://0.0.0.0:8080  failMode=$failMode');

  await for (final req in server) {
    final path = req.uri.path;
    final res = req.response..headers.contentType = ContentType.json;

    if (req.method == 'POST' && path == '/deliveries') {
      final body = jsonDecode(await utf8.decoder.bind(req).join())
          as Map<String, dynamic>;
      print('POST /deliveries parcel=${body['parcelId']}');

      if (failMode) {
        res.statusCode = 500;
        res.write(jsonEncode({'error': 'simulated failure'}));
      } else {
        final id = body['parcelId'] as String;
        final existing = store[id];
        final incoming = DateTime.parse(body['updatedAt'] as String);
        if (existing != null &&
            DateTime.parse(existing['updatedAt'] as String)
                .isAfter(incoming)) {
          // Server copy is newer: tell the client.
          res.statusCode = 409;
          res.write(jsonEncode({'conflict': true, 'server': existing}));
        } else {
          store[id] = body;
          res.statusCode = 201;
          res.write(jsonEncode({'ok': true}));
        }
      }
    } else if (req.method == 'PUT' && path.startsWith('/_seed/')) {
      // Test helper: plant a "newer server copy" for a parcel.
      final id = path.substring('/_seed/'.length);
      final body = jsonDecode(await utf8.decoder.bind(req).join())
          as Map<String, dynamic>;
      store[id] = body;
      print('SEEDED server copy for $id');
      res.statusCode = 200;
      res.write(jsonEncode({'seeded': id}));
    } else {
      res.statusCode = 404;
      res.write(jsonEncode({'error': 'not found'}));
    }
    await res.close();
  }
}