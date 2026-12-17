import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/backup_container.dart';
import '../data/local_backup_service.dart';

class LocalBackupState {
  const LocalBackupState({
    this.busy = false,
    this.encrypted = false,
    this.destination,
    this.stage,
    this.error,
    this.saved,
  });
  final bool busy, encrypted;
  final BackupDestination? destination;
  final String? stage, error;
  final SavedBackup? saved;
}

class LocalBackupCubit extends Cubit<LocalBackupState> {
  LocalBackupCubit(this.service) : super(const LocalBackupState());
  final LocalBackupService service;
  void encryption(bool enabled) => emit(
    LocalBackupState(encrypted: enabled, destination: state.destination),
  );
  Future<void> load() async {
    final initial = state;
    try {
      final destination = await service.storage.destination();
      if (!isClosed && identical(state, initial))
        emit(
          LocalBackupState(
            encrypted: state.encrypted,
            destination: destination,
          ),
        );
    } catch (_) {
      /* The picker remains available. */
    }
  }

  Future<void> choose() async {
    if (state.busy) return;
    emit(
      LocalBackupState(
        busy: true,
        encrypted: state.encrypted,
        destination: state.destination,
        stage: 'destination',
      ),
    );
    try {
      final destination = await service.storage.chooseDestination();
      if (!isClosed)
        emit(
          LocalBackupState(
            encrypted: state.encrypted,
            destination: destination ?? state.destination,
          ),
        );
    } catch (e) {
      _failure(e);
    }
  }

  Future<void> create(String? password) async {
    if (state.busy) return;
    emit(
      LocalBackupState(
        busy: true,
        encrypted: state.encrypted,
        destination: state.destination,
        stage: 'snapshot',
      ),
    );
    try {
      final saved = await service.create(
        password: password,
        onStage: (stage) {
          if (!isClosed)
            emit(
              LocalBackupState(
                busy: true,
                encrypted: state.encrypted,
                destination: state.destination,
                stage: stage,
              ),
            );
        },
      );
      final destination = saved == null
          ? state.destination
          : BackupDestination(state.destination?.uri ?? '', saved.destination);
      if (!isClosed)
        emit(
          LocalBackupState(
            encrypted: state.encrypted,
            destination: destination,
            saved: saved,
          ),
        );
    } catch (e) {
      _failure(e);
    }
  }

  Future<void> locate() async {
    try {
      await service.storage.locate();
    } catch (e) {
      _failure(e);
    }
  }

  void _failure(Object e) {
    if (!isClosed)
      emit(
        LocalBackupState(
          encrypted: state.encrypted,
          destination: state.destination,
          error: e is BackupFailure ? e.code : 'failed',
        ),
      );
  }
}
