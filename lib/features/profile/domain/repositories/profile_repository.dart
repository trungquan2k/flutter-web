import 'package:personal_ideal_web/features/profile/domain/entities/profile_entity.dart';

abstract class ProfileRepository {
  Future<ProfileEntity> getProfile(String id);

  Future<List<ProfileEntity>> getProfileList();
}
