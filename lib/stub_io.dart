// Stub file for dart:io on web platforms
// This file is only used when compiling for web

// ignore_for_file: avoid_classes_with_only_static_members

class File {
  File(String path);

  String get path => '';

  Future<File> writeAsString(String contents) async => this;
  Future<String> readAsString() async => '';
}

class Directory {
  Directory(String path);
  String get path => '';
}
