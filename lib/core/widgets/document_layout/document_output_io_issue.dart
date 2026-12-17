import 'package:transit/modules/document_layout/domain/document_output_contract.dart';

/// Map only known OS file errors. Win32 codes must not be confused with POSIX
/// errno; unknown provider/plugin failures remain generic rather than guessed.
OutputIssue documentFileSystemIssue(int? code, {required bool windows}) {
  if (windows) {
    return switch (code) {
      80 || 183 => OutputIssue.fileExists,
      5 || 32 || 33 => OutputIssue.accessDenied,
      39 || 112 => OutputIssue.diskFull,
      87 || 123 || 206 => OutputIssue.invalidInput,
      _ => OutputIssue.outputFailure,
    };
  }
  return switch (code) {
    1 || 13 || 30 => OutputIssue.accessDenied,
    17 => OutputIssue.fileExists,
    28 => OutputIssue.diskFull,
    22 || 36 => OutputIssue.invalidInput,
    _ => OutputIssue.outputFailure,
  };
}
