import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/features/profile/domain/entities/profile_entity.dart';
import 'package:personal_ideal_web/features/profile/domain/repositories/profile_repository.dart';
import 'package:personal_ideal_web/features/profile/presentation/cubit/profile_cubit.dart';

class _FakeProfileRepository implements ProfileRepository {
  @override
  Future<ProfileEntity> getProfile(String id) async {
    return ProfileEntity(id: id, title: 'Demo');
  }

  @override
  Future<List<ProfileEntity>> getProfileList() async {
    return const [
      ProfileEntity(id: '1', title: 'One'),
      ProfileEntity(id: '2', title: 'Two'),
    ];
  }
}

void main() {
  test('ProfileCubit loadList success', () async {
    final cubit = ProfileCubit(_FakeProfileRepository());
    await cubit.loadList();
    expect(cubit.state.status, ProfileStatus.success);
    expect(cubit.state.items.length, 2);
    await cubit.close();
  });
}
