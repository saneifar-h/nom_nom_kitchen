import 'dart:io';
import 'dart:ui';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class CachingTileProvider extends TileProvider {
  CachingTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final uri = getTileUrl(coordinates, options);
    return CachedNetworkImageProvider(uri);
  }
}

class CachedNetworkImageProvider
    extends ImageProvider<CachedNetworkImageProvider> {
  final String url;
  final double scale;

  CachedNetworkImageProvider(this.url, {this.scale = 1.0});

  @override
  Future<CachedNetworkImageProvider> obtainKey(ImageConfiguration configuration) {
    return Future.value(this);
  }

  @override
  ImageStreamCompleter loadImage(
      CachedNetworkImageProvider key, ImageDecoderCallback decode) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key),
      scale: key.scale,
    );
  }

  Future<Codec> _loadAsync(CachedNetworkImageProvider key) async {
    final cacheDir = await getTemporaryDirectory();
    final filePath = p.join(cacheDir.path, Uri.encodeComponent(key.url));
    final file = File(filePath);

    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      return await PaintingBinding.instance.instantiateImageCodecWithSize(await ImmutableBuffer.fromUint8List(bytes));
    } else {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(key.url));
      request.headers.add('User-Agent', 'com.nom_nom_kitchen.app');
      final response = await request.close();
      final bytes = await response.expand((chunk) => chunk).toList();
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      return await PaintingBinding.instance.instantiateImageCodecWithSize(await ImmutableBuffer.fromUint8List(Uint8List.fromList(bytes)));
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedNetworkImageProvider &&
          runtimeType == other.runtimeType &&
          url == other.url &&
          scale == other.scale;

  @override
  int get hashCode => url.hashCode ^ scale.hashCode;
}
