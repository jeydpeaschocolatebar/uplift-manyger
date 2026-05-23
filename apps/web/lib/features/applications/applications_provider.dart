import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import 'application_model.dart';

final applicationsProvider =
    StateNotifierProvider<ApplicationsNotifier, AsyncValue<List<Application>>>(
  (ref) => ApplicationsNotifier(ref),
);

class ApplicationsNotifier extends StateNotifier<AsyncValue<List<Application>>> {
  final Ref _ref;

  ApplicationsNotifier(this._ref) : super(const AsyncLoading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncLoading();
    try {
      final dio = _ref.read(apiClientProvider);
      final res = await dio.get('/applications');
      final list = (res.data as List)
          .map((e) => Application.fromJson(e as Map<String, dynamic>))
          .toList();
      state = AsyncData(list);
    } catch (e, s) {
      state = AsyncError(e, s);
    }
  }

  Future<Application?> create(Map<String, dynamic> data) async {
    try {
      final dio = _ref.read(apiClientProvider);
      final res = await dio.post('/applications', data: data);
      final app = Application.fromJson(res.data as Map<String, dynamic>);
      state = state.whenData((list) => [app, ...list]);
      return app;
    } catch (_) {
      return null;
    }
  }
}

final applicationDetailProvider =
    FutureProvider.family<Application, int>((ref, id) async {
  final dio = ref.read(apiClientProvider);
  final res = await dio.get('/applications/$id');
  return Application.fromJson(res.data as Map<String, dynamic>);
});
