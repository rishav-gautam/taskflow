import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../../data/datasources/mock_data_source.dart';
import '../../../data/datasources/secure_storage.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/repositories/user_repository.dart';
import '../domain/user_profile.dart';
import 'profile_state.dart';

class ProfileNotifier extends StateNotifier<ProfileState> {
  final UserRepository _userRepository;
  final SecureStorage _secureStorage;
  final MockDataSource _mockDataSource;

  ProfileNotifier({
    required UserRepository userRepository,
    required SecureStorage secureStorage,
    required MockDataSource mockDataSource,
  })  : _userRepository = userRepository,
        _secureStorage = secureStorage,
        _mockDataSource = mockDataSource,
        super(const ProfileState.initial());

  Future<void> loadProfile() async {
    state = const ProfileState.loading();
    try {
      final session = await _secureStorage.getSessionMetadata();
      final userId = session?['user_id'] ?? '';
      final orgId = session?['org_id'] ?? '';
      final roleStr = session?['role'] ?? 'member';
      final role = UserRole.fromJson(roleStr);

      final user = await _userRepository.getUserById(userId);

      String orgName = 'Acme Corp';
      try {
        final orgs = await _mockDataSource.getOrganizations();
        final org = orgs.cast<dynamic>().firstWhere(
              (o) => o.id == orgId,
              orElse: () => null,
            );
        if (org != null) {
          orgName = org.name;
        }
      } catch (_) {}

      final profile = UserProfile(
        id: user.id,
        name: user.name,
        email: user.email,
        avatarUrl: user.avatarUrl,
        orgName: orgName,
        orgId: orgId,
        role: role,
      );

      state = ProfileState.success(profile);
    } catch (e) {
      state = ProfileState.error(e.toString());
    }
  }
}

final profileNotifierProvider =
    StateNotifierProvider.autoDispose<ProfileNotifier, ProfileState>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  final mockDataSource = ref.watch(mockDataSourceProvider);

  final notifier = ProfileNotifier(
    userRepository: userRepo,
    secureStorage: secureStorage,
    mockDataSource: mockDataSource,
  );
  notifier.loadProfile();
  return notifier;
});
