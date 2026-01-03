import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:mongo_dart/mongo_dart.dart';

// CORS middleware
Middleware corsHeaders() {
  return (Handler handler) {
    return (Request request) async {
      // Handle preflight requests
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
        });
      }

      // Add CORS headers to all responses
      final response = await handler(request);
      return response.change(headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
      });
    };
  };
}

void main() async {
  Db? db;
  try {
    db = await Db.create(
        'mongodb+srv://Walid:walidorabi777@walid-db.dtsbsni.mongodb.net/?tlsInsecure=true');
    await db.open();
    print('Connected to MongoDB');
  } catch (e) {
    print('Failed to connect to MongoDB: $e');
    print('Please check your MongoDB Atlas configuration:');
    print('1. Ensure your IP is whitelisted in Network Access.');
    print('2. Verify the username and password.');
    print('3. Check if the cluster is running.');
    return;
  }
  final collection = db.collection('recipes');

  final router = Router();

  // Get all recipes
  router.get('/recipes', (Request request) async {
    final recipes = await collection.find().toList();
    return Response.ok(jsonEncode(recipes),
        headers: {'Content-Type': 'application/json'});
  });

  // Add a recipe
  router.post('/recipes', (Request request) async {
    final body = await request.readAsString();
    final data = jsonDecode(body);
    // Basic validation
    if (data is! Map ||
        !data.containsKey('title') ||
        !data.containsKey('ingredients')) {
      return Response(400,
          body: jsonEncode({'error': 'Invalid recipe data'}),
          headers: {'Content-Type': 'application/json'});
    }
    final Map<String, dynamic> recipeData = Map<String, dynamic>.from(data);
    final result = await collection.insertOne(recipeData);
    if (result.isSuccess) {
      // Add the generated _id to the response
      final inserted = {...recipeData, '_id': result.id};
      return Response.ok(jsonEncode(inserted),
          headers: {'Content-Type': 'application/json'});
    } else {
      return Response.internalServerError(
          body: jsonEncode({'error': 'Insert failed'}),
          headers: {'Content-Type': 'application/json'});
    }
  });

  // Delete a recipe by id
  router.delete('/recipes/<id>', (Request request, String id) async {
    await collection.deleteOne({'_id': ObjectId.parse(id)});
    return Response.ok(jsonEncode({'status': 'deleted'}),
        headers: {'Content-Type': 'application/json'});
  });

  final handler = const Pipeline()
      .addMiddleware(corsHeaders())
      .addMiddleware(logRequests())
      .addHandler(router);

  final server = await io.serve(handler, 'localhost', 8080);
  print('Server listening on localhost:${server.port}');
}
