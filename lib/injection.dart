import 'package:get_it/get_it.dart';

import 'bloc/missions/missions_bloc.dart';
import 'bloc/timer/timer_bloc.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';

final GetIt getIt = GetIt.instance;

void setupLocator({
  StorageService? storageService,
  AudioService? audioService,
}) {
  if (getIt.isRegistered<StorageService>()) {
    getIt.reset();
  }

  getIt.registerLazySingleton<StorageService>(
    () => storageService ?? WebStorageService(),
  );

  getIt.registerLazySingleton<AudioService>(
    () => audioService ?? WebAudioService(),
  );

  getIt.registerLazySingleton<MissionsBloc>(
    () => MissionsBloc(storageService: getIt<StorageService>()),
  );

  getIt.registerLazySingleton<TimerBloc>(
    () => TimerBloc(
      storageService: getIt<StorageService>(),
      audioService: getIt<AudioService>(),
    ),
  );
}
