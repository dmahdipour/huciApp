import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image/image.dart' as img;
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class AvatarCropperScreen extends StatefulWidget {
  final String imagePath;
  final Function(String croppedPath) onCropComplete;

  const AvatarCropperScreen({
    super.key,
    required this.imagePath,
    required this.onCropComplete,
  });

  @override
  State<AvatarCropperScreen> createState() => _AvatarCropperScreenState();
}

class _AvatarCropperScreenState extends State<AvatarCropperScreen> {
  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _offset = Offset.zero;
  Offset _previousOffset = Offset.zero;
  final double _cropSize = 250.0;
  bool _isProcessing = false;

  final GlobalKey _imageKey = GlobalKey();

  void _onScaleStart(ScaleStartDetails details) {
    _previousScale = _scale;
    _previousOffset = _offset;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // details.scale is the total scale since the gesture started
      _scale = (_previousScale * details.scale).clamp(0.5, 3.0);
      // details.focalPointDelta is the distance moved since the last update
      _offset = _previousOffset + details.focalPointDelta;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1628),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          localizations.editProfilePicture,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isProcessing ? null : _cropAndSave,
            child:
                _isProcessing
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : Text(
                      localizations.done,
                      style: const TextStyle(
                        color: Color(0xFF00CED1),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: GestureDetector(
              onScaleStart: _onScaleStart,
              onScaleUpdate: _onScaleUpdate,
              child: RepaintBoundary(
                key: _imageKey,
                child: Transform(
                  transform:
                      Matrix4.identity()
                        ..translate(_offset.dx, _offset.dy)
                        ..scale(_scale),
                  alignment: Alignment.center,
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          CustomPaint(
            size: Size.infinite,
            painter: CropFramePainter(cropSize: _cropSize),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  localizations.pinchToZoomAndDrag,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cropAndSave() async {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    setState(() => _isProcessing = true);
    try {
      final renderBox =
          _imageKey.currentContext!.findRenderObject() as RenderBox;
      final displayWidth = renderBox.size.width;
      final displayHeight = renderBox.size.height;

      final imageBytes = await File(widget.imagePath).readAsBytes();
      final originalImage = img.decodeImage(imageBytes)!;

      final originalWidth = originalImage.width.toDouble();
      final originalHeight = originalImage.height.toDouble();

      // 1. Calculate the actual painted size of the image (BoxFit.contain)
      double paintedWidth, paintedHeight;
      if (originalWidth / originalHeight > displayWidth / displayHeight) {
        paintedWidth = displayWidth;
        paintedHeight = originalHeight * (displayWidth / originalWidth);
      } else {
        paintedHeight = displayHeight;
        paintedWidth = originalWidth * (displayHeight / originalHeight);
      }

      final imageTopLeftX = (displayWidth - paintedWidth) / 2;
      final imageTopLeftY = (displayHeight - paintedHeight) / 2;

      // 2. The crop area is centered on the screen. The user's pan offset moves the image.
      final cropCenterXInPainted = (displayWidth / 2) - _offset.dx;
      final cropCenterYInPainted = (displayHeight / 2) - _offset.dy;

      // 3. Convert to original image coordinates
      final scale = paintedWidth / originalWidth;
      final cropCenterXInOriginal =
          (cropCenterXInPainted - imageTopLeftX) / scale;
      final cropCenterYInOriginal =
          (cropCenterYInPainted - imageTopLeftY) / scale;

      final cropSizeInOriginal = _cropSize / scale / _scale;

      final x = (cropCenterXInOriginal - cropSizeInOriginal / 2).toInt().clamp(
        0,
        originalImage.width - cropSizeInOriginal.toInt(),
      );
      final y = (cropCenterYInOriginal - cropSizeInOriginal / 2).toInt().clamp(
        0,
        originalImage.height - cropSizeInOriginal.toInt(),
      );

      final cropSizeInt = cropSizeInOriginal.toInt();

      // 4. Crop and resize
      final croppedImage = img.copyCrop(
        originalImage,
        x: x,
        y: y,
        width: cropSizeInt,
        height: cropSizeInt,
      );

      final resizedImage = img.copyResize(
        croppedImage,
        width: 512,
        height: 512,
      );
      final croppedBytes = img.encodeJpg(resizedImage, quality: 90);

      final tempFile = File(
        '${Directory.systemTemp.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(croppedBytes);

      if (mounted) {
        widget.onCropComplete(tempFile.path);
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('❌ Cropping error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.cropErrorMessage(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isProcessing = false);
      }
    }
  }
}

class CropFramePainter extends CustomPainter {
  final double cropSize;
  CropFramePainter({required this.cropSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.6);
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    final cropRect = Rect.fromCenter(
      center: center,
      width: cropSize,
      height: cropSize,
    );

    final path =
        Path()
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
          ..addRect(cropRect);

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withOpacity(0.6)
        ..blendMode = BlendMode.dstOut,
    );

    canvas.drawRect(
      cropRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawCornerMarkers(canvas, cropRect);
  }

  void _drawCornerMarkers(Canvas canvas, Rect rect) {
    final paint =
        Paint()
          ..color = const Color(0xFF00CED1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;
    final cornerLength = rect.width * 0.15;

    canvas.drawLine(
      Offset(rect.left, rect.top + cornerLength),
      Offset(rect.left, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left + cornerLength, rect.top),
      paint,
    );

    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.top),
      Offset(rect.right, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.top + cornerLength),
      paint,
    );

    canvas.drawLine(
      Offset(rect.left, rect.bottom - cornerLength),
      Offset(rect.left, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left + cornerLength, rect.bottom),
      paint,
    );

    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.bottom),
      Offset(rect.right, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right, rect.bottom - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
