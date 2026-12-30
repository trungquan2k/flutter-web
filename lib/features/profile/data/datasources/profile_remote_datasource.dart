import 'package:personal_ideal_web/features/profile/data/models/profile_dto.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileDto> fetchProfile(String id);

  Future<List<ProfileDto>> fetchProfileList();
}
