import 'package:get_it/get_it.dart';
import 'package:test_integration/features/api/article_api.dart';
import 'package:test_integration/features/repository/article_repository.dart';
import 'package:test_integration/features/repository/auth_repository.dart';

final sl = GetIt.instance;
Future<void> initializeDependencies() async {
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerFactory<AuthRepository>(AuthRepository.new);
  }
  
  if (!sl.isRegistered<ArticleApi>()) {
    sl.registerSingleton<ArticleApi>(ArticleApi());
  }
  
  if (!sl.isRegistered<ArticleRepository>()) {
    sl.registerFactory<ArticleRepository>(
      () => ArticleRepository(articleApi: sl()),
    );
  }
}
