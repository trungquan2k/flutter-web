import 'package:personal_ideal_web/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:personal_ideal_web/features/profile/domain/entities/profile_entity.dart';
import 'package:personal_ideal_web/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remote,
  }) : _remote = remote;

  final ProfileRemoteDataSource _remote;

  @override
  Future<ProfileEntity> getProfile(String id) async {
    final dto = await _remote.fetchProfile(id);
    return dto.toEntity();
  }

  @override
  Future<List<ProfileEntity>> getProfileList() async {
    final list = await _remote.fetchProfileList();
    return list.map((e) => e.toEntity()).toList();
  }
}
