import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Файл, выбранный на телефоне, перед загрузкой на сервер.
class PickedFile {
  const PickedFile(this.bytes, this.name, this.mime, {this.forcedKind});
  final Uint8List bytes;
  final String name;
  final String mime;

  /// Фото документа или удостоверения — на сервере это «документ».
  final String? forcedKind;
  PickedFile asDoc() => PickedFile(bytes, name, mime, forcedKind: 'doc');

  /// photo / video / doc — как `attachment_kind` на сервере.
  String get kind =>
      forcedKind ??
      (mime.startsWith('video/')
          ? 'video'
          : mime == 'application/pdf'
          ? 'doc'
          : 'photo');

  String get ext {
    final i = name.lastIndexOf('.');
    if (i > 0 && i < name.length - 1) {
      return name.substring(i + 1).toLowerCase();
    }
    return switch (mime) {
      'video/mp4' => 'mp4',
      'video/quicktime' => 'mov',
      'image/png' => 'png',
      'image/webp' => 'webp',
      'image/heic' => 'heic',
      'application/pdf' => 'pdf',
      _ => 'jpg',
    };
  }
}

/// Тип файла по расширению (ImagePicker не всегда его знает).
String mimeFor(String name, [String? given]) {
  if (given != null && given.contains('/')) return given;
  final n = name.toLowerCase();
  if (n.endsWith('.png')) return 'image/png';
  if (n.endsWith('.webp')) return 'image/webp';
  if (n.endsWith('.heic') || n.endsWith('.heif')) return 'image/heic';
  if (n.endsWith('.mp4')) return 'video/mp4';
  if (n.endsWith('.mov')) return 'video/quicktime';
  if (n.endsWith('.pdf')) return 'application/pdf';
  return 'image/jpeg';
}

Future<PickedFile> _read(XFile f) async =>
    PickedFile(await f.readAsBytes(), f.name, mimeFor(f.name, f.mimeType));

/// Выбор файлов с телефона. Фото сжимаются до 1600 px — так быстрее
/// загружаются по мобильной связи.
class FilePick {
  static final _picker = ImagePicker();

  static Future<List<PickedFile>> photos() async {
    final list = await _picker.pickMultiImage(maxWidth: 1600, imageQuality: 85);
    return Future.wait(list.map(_read));
  }

  static Future<PickedFile?> photo({bool camera = false}) async {
    final f = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return f == null ? null : _read(f);
  }

  /// Видеообращение: до 3 минут, чтобы файл не был огромным.
  static Future<PickedFile?> video() async {
    final f = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 3),
    );
    return f == null ? null : _read(f);
  }
}
