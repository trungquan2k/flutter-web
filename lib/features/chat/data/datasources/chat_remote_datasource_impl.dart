import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/network/api_paths.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';
import 'package:personal_ideal_web/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:personal_ideal_web/features/chat/data/models/chat_dto.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._dio);

  final Dio _dio;


  @override
  Future<ChatDto> fetchChat(String id) async {
    final response = await _dio.get<dynamic>('$ApiPaths.chat/$id');
    return ApiResponse.parseObject(
      response.data,
      fromJson: ChatDto.fromJson,
    ).requireData();
  }

  @override
  Future<List<ChatDto>> fetchChatList() async {
    final response = await _dio.get<dynamic>(ApiPaths.chat);
    return ApiResponse.parseList(
      response.data,
      fromJson: ChatDto.fromJson,
    ).requireData();
  }
}
