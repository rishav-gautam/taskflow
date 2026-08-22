abstract interface class LocalCacheDataSource {
  Future<void> initialize();
  Future<void> clear();
}

class LocalCacheDataSourceImpl implements LocalCacheDataSource {
  @override
  Future<void> initialize() async {
    // Hive initialization will be completed in local cache phases.
  }

  @override
  Future<void> clear() async {
    // Clear cache logic will be completed in local cache phases.
  }
}
