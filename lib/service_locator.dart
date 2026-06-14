import 'package:get_it/get_it.dart';
import 'data/local/notes_local_datasource.dart';
import 'data/remote/api_client.dart';
import 'data/remote/notes_remote_datasource.dart';
import 'repository/notes_repository.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerSingleton<ApiClient>(ApiClient());
  getIt.registerSingleton<NotesLocalDatasource>(NotesLocalDatasource());
  getIt.registerSingleton<NotesRemoteDatasource>(
    NotesRemoteDatasource(getIt<ApiClient>()),
  );
  getIt.registerSingleton<NotesRepository>(
    NotesRepository(
      local: getIt<NotesLocalDatasource>(),
      remote: getIt<NotesRemoteDatasource>(),
    ),
  );
}
