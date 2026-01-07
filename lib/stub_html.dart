// Stub file for dart:html on non-web platforms
// This file is only used when compiling for non-web platforms

// ignore_for_file: avoid_classes_with_only_static_members

class Blob {
  Blob(List<dynamic> parts, [String? type]);
}

class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static void revokeObjectUrl(String url) {}
}

class AnchorElement {
  AnchorElement({String? href});
  String href = '';
  String download = '';
  CssStyleDeclaration style = CssStyleDeclaration();
  void click() {}
  void setAttribute(String name, String value) {}
}

class CssStyleDeclaration {
  String display = '';
}

class HtmlDocument {
  HtmlBody? body;
}

class HtmlBody {
  List<dynamic> children = [];
}

HtmlDocument document = HtmlDocument();
