import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/connectivity/connectivity_cubit.dart';
import '../bloc/connectivity/connectivity_state.dart';
import '../bloc/notes/notes_bloc.dart';
import '../bloc/notes/notes_event.dart';
import '../bloc/notes/notes_state.dart';
import '../bloc/sync/sync_bloc.dart';
import '../bloc/sync/sync_event.dart';
import '../bloc/sync/sync_state.dart';
import '../models/sync_status.dart';
import '../repository/notes_repository.dart';
import '../service_locator.dart';
import 'screens/notes_list_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>(
          create: (_) => ConnectivityCubit(),
        ),
        BlocProvider<NotesBloc>(
          create: (_) =>
              NotesBloc(getIt<NotesRepository>())..add(const LoadNotes()),
        ),
        BlocProvider<SyncBloc>(
          create: (_) => SyncBloc(getIt<NotesRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Offline Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: _AppRoot(),
      ),
    );
  }
}

/// Wires connectivity → sync, and sync success → note refresh, at the root.
class _AppRoot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // When we go online, kick off a sync.
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (prev, curr) => !prev.isOnline && curr.isOnline,
          listener: (context, _) {
            context.read<SyncBloc>().add(const TriggerSync());
          },
        ),
        // After a successful sync, reload the notes list.
        BlocListener<SyncBloc, SyncState>(
          listenWhen: (_, curr) => curr is SyncSuccess,
          listener: (context, _) {
            context.read<NotesBloc>().add(const RefreshNotes());
          },
        ),
        // Trigger sync whenever there are pending notes (covers initial load
        // AND every Create/Update/Delete while online).
        // No sync loop risk: after sync completes, RefreshNotes reloads all
        // notes as 'synced', so listenWhen returns false and stops firing.
        BlocListener<NotesBloc, NotesState>(
          listenWhen: (_, curr) =>
              curr is NotesLoaded &&
              curr.notes.any((n) => n.syncStatus == SyncStatus.pending),
          listener: (context, _) {
            final isOnline =
                context.read<ConnectivityCubit>().state.isOnline;
            if (isOnline) {
              context.read<SyncBloc>().add(const TriggerSync());
            }
          },
        ),
      ],
      child: const NotesListScreen(),
    );
  }
}
