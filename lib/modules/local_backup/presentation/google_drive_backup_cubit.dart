import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/backup_container.dart';
import '../data/google_drive_api.dart';
import '../data/google_drive_backup_service.dart';
import '../data/local_backup_service.dart';

class GoogleDriveBackupState {
  const GoogleDriveBackupState({
    this.email,
    this.files = const [],
    this.busy = false,
    this.stage,
    this.progress,
    this.error,
    this.saved,
    this.downloaded = false,
  });
  final String? email;
  final List<DriveBackupFile> files;
  final bool busy;
  final String? stage, error;
  final double? progress;
  final SavedBackup? saved;
  final bool downloaded;
}

class GoogleDriveBackupCubit extends Cubit<GoogleDriveBackupState> {
  GoogleDriveBackupCubit(this.service) : super(const GoogleDriveBackupState());
  final GoogleDriveBackupService service;

  Future<void> load() async {
    if (isClosed) return;
    emit(const GoogleDriveBackupState(busy: true, stage: 'connecting'));
    try {
      final email = await service.restore();
      if (isClosed) return;
      emit(GoogleDriveBackupState(email: email));
      if (email != null) await refresh();
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> connect() async {
    if (state.busy) return;
    emit(const GoogleDriveBackupState(busy: true, stage: 'connecting'));
    try {
      final email = await service.connect();
      if (isClosed) return;
      emit(GoogleDriveBackupState(email: email));
      await refresh();
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> disconnect() async {
    if (state.busy) return;
    emit(
      GoogleDriveBackupState(
        email: state.email,
        files: state.files,
        busy: true,
        stage: 'disconnecting',
      ),
    );
    try {
      await service.disconnect();
      if (!isClosed) emit(const GoogleDriveBackupState());
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> refresh() async {
    if (state.busy) return;
    emit(
      GoogleDriveBackupState(
        email: state.email,
        files: state.files,
        busy: true,
        stage: 'listing',
      ),
    );
    try {
      final files = await service.list();
      if (!isClosed) {
        emit(GoogleDriveBackupState(email: state.email, files: files));
      }
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> create(String password) async {
    if (state.busy) return;
    emit(
      GoogleDriveBackupState(
        email: state.email,
        files: state.files,
        busy: true,
        stage: 'snapshot',
        progress: 0,
      ),
    );
    try {
      final saved = await service.create(
        password,
        onStage: (stage) {
          if (!isClosed) {
            emit(
              GoogleDriveBackupState(
                email: state.email,
                files: state.files,
                busy: true,
                stage: stage,
                progress: state.progress,
              ),
            );
          }
        },
        onProgress: (progress) {
          if (!isClosed) {
            emit(
              GoogleDriveBackupState(
                email: state.email,
                files: state.files,
                busy: true,
                stage: 'uploading',
                progress: progress,
              ),
            );
          }
        },
      );
      if (isClosed) return;
      emit(
        GoogleDriveBackupState(
          email: state.email,
          files: state.files,
          saved: saved,
        ),
      );
      await refresh();
      if (!isClosed) {
        emit(
          GoogleDriveBackupState(
            email: state.email,
            files: state.files,
            saved: saved,
          ),
        );
      }
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> download(DriveBackupFile file) async {
    if (state.busy || state.email == null) return;
    emit(
      GoogleDriveBackupState(
        email: state.email,
        files: state.files,
        busy: true,
        stage: 'downloading',
      ),
    );
    try {
      final bytes = await service.download(file);
      if (isClosed || service.email != state.email) return;
      final saved = await FilePicker.saveFile(
        fileName: file.name,
        bytes: bytes,
        mimeType: 'application/octet-stream',
      );
      if (!isClosed) {
        emit(
          GoogleDriveBackupState(
            email: state.email,
            files: state.files,
            downloaded: saved != null,
          ),
        );
      }
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object error) {
    if (isClosed) return;
    emit(
      GoogleDriveBackupState(
        email: state.email,
        files: state.files,
        error: error is BackupFailure ? error.code : 'drive',
      ),
    );
  }
}
