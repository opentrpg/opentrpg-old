import 'package:dio/dio.dart' show Options;
import 'package:opentrpg_core/core/network/api_client.dart';

const dnd5eRoot = '/api/v1/systems/dnd5e';

abstract class Dnd5eRepositoryBase {
  Dnd5eRepositoryBase(this.client);

  final ApiClient client;

  Future<Map<String, dynamic>> jsonRequest(String method, String path, {Object? data}) async {
    final response = await client.dio.request<Map<String, dynamic>>(
      path,
      data: data,
      options: Options(method: method),
    );
    return response.data!;
  }
}
