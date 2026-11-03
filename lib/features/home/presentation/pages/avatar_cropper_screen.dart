import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image/image.dart' as img;
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/tap_sound.dart';

enum _CropHandle { topLeft, topRight, bottomLeft, bottomRight }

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

class _AvatarCropperScreenState extends State<AvatarCropperScreen>
    with TickerProviderStateMixin {
  static const double _minCropSize = 60.0;
  static const double _handleHitRadius = 28.0;
  static const double _previewSize = 64.0;

  img.Image? _decodedImage;
  double? _originalWidth;
  double? _originalHeight;

  Rect? _imageRect; // where the image is actually painted on screen
  Rect? _cropRect; // the draggable/resizable crop border

  _CropHandle? _activeHandle;
  bool _isMovingCrop = false;
  bool _wasEdgeClamped = false;
  Offset _dragStartLocal = Offset.zero;
  Rect _dragStartCropRect = Rect.zero;

  bool _isProcessing = false;
  bool _loadError = false;

  late final AnimationController _entranceController;
  late final Animation<double> _entranceAnimation;

  // Drives handle glow size + grid-line opacity while actively dragging.
  late final AnimationController _handleFeedbackController;

  // Smoothly animates the crop rect back to default on double-tap.
  late final AnimationController _snapController;
  late final CurvedAnimation _snapCurve;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _entranceAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    _handleFeedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _snapCurve = CurvedAnimation(
      parent: _snapController,
      curve: Curves.easeOutBack,
    );

    _loadImage();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _handleFeedbackController.dispose();
    _snapController.dispose();
    super.dispose();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw Exception('Could not decode image');
      if (!mounted) return;
      setState(() {
        _decodedImage = decoded;
        _originalWidth = decoded.width.toDouble();
        _originalHeight = decoded.height.toDouble();
      });
      _entranceController.forward();
    } catch (e) {
      debugPrint('  Failed to load image: $e');
      if (mounted) setState(() => _loadError = true);
    }
  }

  Rect _computeImageRect(Size canvasSize) {
    final ow = _originalWidth!;
    final oh = _originalHeight!;
    double paintedWidth, paintedHeight;
    if (ow / oh > canvasSize.width / canvasSize.height) {
      paintedWidth = canvasSize.width;
      paintedHeight = oh * (canvasSize.width / ow);
    } else {
      paintedHeight = canvasSize.height;
      paintedWidth = ow * (canvasSize.height / oh);
    }
    final left = (canvasSize.width - paintedWidth) / 2;
    final top = (canvasSize.height - paintedHeight) / 2;
    return Rect.fromLTWH(left, top, paintedWidth, paintedHeight);
  }

  Rect _defaultCropRect(Rect imageRect) {
    final size = min(imageRect.width, imageRect.height) * 0.8;
    return Rect.fromCenter(center: imageRect.center, width: size, height: size);
  }

  _CropHandle? _hitTestHandle(Offset pos, Rect rect) {
    final corners = <_CropHandle, Offset>{
      _CropHandle.topLeft: rect.topLeft,
      _CropHandle.topRight: rect.topRight,
      _CropHandle.bottomLeft: rect.bottomLeft,
      _CropHandle.bottomRight: rect.bottomRight,
    };
    for (final entry in corners.entries) {
      if ((pos - entry.value).distance <= _handleHitRadius) return entry.key;
    }
    return null;
  }

  void _onPanStart(DragStartDetails details) {
    if (_cropRect == null) return;
    final pos = details.localPosition;
    _activeHandle = _hitTestHandle(pos, _cropRect!);
    _isMovingCrop = _activeHandle == null && _cropRect!.contains(pos);
    _dragStartLocal = pos;
    _dragStartCropRect = _cropRect!;
    _wasEdgeClamped = false;

    if (_activeHandle != null || _isMovingCrop) {
      HapticFeedback.lightImpact();
      _handleFeedbackController.forward();
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_cropRect == null || _imageRect == null) return;
    if (_activeHandle == null && !_isMovingCrop) return;

    final pos = details.localPosition;
    setState(() {
      if (_activeHandle != null) {
        final result = _resizeCropRect(_activeHandle!, pos, _imageRect!);
        _cropRect = result.rect;
        _handleClampHaptic(result.wasClamped);
      } else if (_isMovingCrop) {
        final delta = pos - _dragStartLocal;
        final result = _moveCropRect(_dragStartCropRect, delta, _imageRect!);
        _cropRect = result.rect;
        _handleClampHaptic(result.wasClamped);
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _activeHandle = null;
    _isMovingCrop = false;
    _handleFeedbackController.reverse();
  }

  void _handleClampHaptic(bool isClamped) {
    if (isClamped && !_wasEdgeClamped) {
      HapticFeedback.selectionClick();
    }
    _wasEdgeClamped = isClamped;
  }

  ({Rect rect, bool wasClamped}) _resizeCropRect(
    _CropHandle handle,
    Offset pointer,
    Rect imageRect,
  ) {
    late Offset fixed;
    late double dxSign;
    late double dySign;

    switch (handle) {
      case _CropHandle.topLeft:
        fixed = _dragStartCropRect.bottomRight;
        dxSign = -1;
        dySign = -1;
        break;
      case _CropHandle.topRight:
        fixed = _dragStartCropRect.bottomLeft;
        dxSign = 1;
        dySign = -1;
        break;
      case _CropHandle.bottomLeft:
        fixed = _dragStartCropRect.topRight;
        dxSign = -1;
        dySign = 1;
        break;
      case _CropHandle.bottomRight:
        fixed = _dragStartCropRect.topLeft;
        dxSign = 1;
        dySign = 1;
        break;
    }

    // Keep it square: use the larger of the horizontal/vertical drag.
    final rawSize = max(
      (pointer.dx - fixed.dx) * dxSign,
      (pointer.dy - fixed.dy) * dySign,
    );

    // Don't let the free corner leave the image bounds.
    final maxDx =
        dxSign > 0 ? imageRect.right - fixed.dx : fixed.dx - imageRect.left;
    final maxDy =
        dySign > 0 ? imageRect.bottom - fixed.dy : fixed.dy - imageRect.top;
    final upperBound = max(_minCropSize, min(maxDx, maxDy));
    final size = rawSize.clamp(_minCropSize, upperBound);
    final wasClamped = (rawSize - size).abs() > 0.5;

    final newCorner = Offset(
      fixed.dx + dxSign * size,
      fixed.dy + dySign * size,
    );
    return (rect: Rect.fromPoints(fixed, newCorner), wasClamped: wasClamped);
  }

  ({Rect rect, bool wasClamped}) _moveCropRect(
    Rect startRect,
    Offset delta,
    Rect imageRect,
  ) {
    final moved = startRect.shift(delta);
    double dx = 0, dy = 0;
    if (moved.left < imageRect.left) dx = imageRect.left - moved.left;
    if (moved.right > imageRect.right) dx = imageRect.right - moved.right;
    if (moved.top < imageRect.top) dy = imageRect.top - moved.top;
    if (moved.bottom > imageRect.bottom) dy = imageRect.bottom - moved.bottom;
    final wasClamped = dx != 0 || dy != 0;
    return (rect: moved.shift(Offset(dx, dy)), wasClamped: wasClamped);
  }

  void _resetCrop() {
    if (_imageRect == null || _cropRect == null) return;
    final target = _defaultCropRect(_imageRect!);
    if ((target.center - _cropRect!.center).distance < 1 &&
        (target.width - _cropRect!.width).abs() < 1) {
      return; // already at default
    }
    HapticFeedback.mediumImpact();
    _animateCropTo(target);
  }

  void _animateCropTo(Rect target) {
    final tween = RectTween(begin: _cropRect, end: target);
    void listener() {
      setState(() => _cropRect = tween.evaluate(_snapCurve));
    }

    _snapController.removeListener(listener);
    _snapController.reset();
    _snapController.addListener(listener);
    _snapController.forward().whenCompleteOrCancel(() {
      _snapController.removeListener(listener);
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
          onPressed: TapSound.withSound(() => Navigator.pop(context)),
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
            onPressed: TapSound.withSound(
              (_isProcessing || _cropRect == null) ? null : _cropAndSave,
            ),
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
      body:
          _loadError
              ? Center(
                child: Text(
                  localizations.cropErrorMessage('Could not load image'),
                  style: const TextStyle(color: Colors.white70),
                ),
              )
              : _decodedImage == null
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00CED1)),
              )
              : LayoutBuilder(
                builder: (context, constraints) {
                  final canvasSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  _imageRect = _computeImageRect(canvasSize);
                  _cropRect ??= _defaultCropRect(_imageRect!);

                  return FadeTransition(
                    opacity: _entranceAnimation,
                    child: ScaleTransition(
                      scale: Tween(
                        begin: 0.96,
                        end: 1.0,
                      ).animate(_entranceAnimation),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.file(
                              File(widget.imagePath),
                              fit: BoxFit.contain,
                            ),
                          ),
                          // Frosted-glass dim, punched through so the crop
                          // square itself stays sharp.
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ClipPath(
                                clipper: _OutsideCropClipper(
                                  cropRect: _cropRect!,
                                ),
                                child: BackdropFilter(
                                  filter: ui.ImageFilter.blur(
                                    sigmaX: 14,
                                    sigmaY: 14,
                                  ),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.35),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: _onPanStart,
                              onPanUpdate: _onPanUpdate,
                              onPanEnd: _onPanEnd,
                              onDoubleTap: _resetCrop,
                              child: AnimatedBuilder(
                                animation: _handleFeedbackController,
                                builder: (context, _) {
                                  return CustomPaint(
                                    size: Size.infinite,
                                    painter: CropFramePainter(
                                      cropRect: _cropRect!,
                                      handleFeedback:
                                          _handleFeedbackController.value,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          // Live circular avatar preview.
                          Positioned(
                            top: 12,
                            right: 16,
                            child: FadeTransition(
                              opacity: _entranceAnimation,
                              child: _buildLivePreview(),
                            ),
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
                    ),
                  );
                },
              ),
    );
  }

  Widget _buildLivePreview() {
    if (_cropRect == null || _imageRect == null) return const SizedBox.shrink();

    final scaleFactor = _previewSize / _cropRect!.width;
    final dx = -_cropRect!.left * scaleFactor;
    final dy = -_cropRect!.top * scaleFactor;

    return Container(
      width: _previewSize,
      height: _previewSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF00CED1), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00CED1).withOpacity(0.4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: Transform(
          transform:
              Matrix4.identity()
                ..translate(dx, dy)
                ..scale(scaleFactor),
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _imageRect!.width,
            height: _imageRect!.height,
            child: Image.file(File(widget.imagePath), fit: BoxFit.fill),
          ),
        ),
      ),
    );
  }

  Future<void> _cropAndSave() async {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    if (_cropRect == null || _imageRect == null || _decodedImage == null) {
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final originalImage = _decodedImage!;
      final scale = _imageRect!.width / originalImage.width;

      final xInOriginal = (_cropRect!.left - _imageRect!.left) / scale;
      final yInOriginal = (_cropRect!.top - _imageRect!.top) / scale;
      final sizeInOriginal = _cropRect!.width / scale;

      final x = xInOriginal.round().clamp(0, originalImage.width - 1).toInt();
      final y = yInOriginal.round().clamp(0, originalImage.height - 1).toInt();
      final size =
          sizeInOriginal
              .round()
              .clamp(1, min(originalImage.width - x, originalImage.height - y))
              .toInt();

      final croppedImage = img.copyCrop(
        originalImage,
        x: x,
        y: y,
        width: size,
        height: size,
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
      debugPrint('  Cropping error: $e');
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

/// Clips to everything OUTSIDE [cropRect] (a "donut" shape), so a blur/dim
/// layer clipped by this only affects the area outside the crop square.
class _OutsideCropClipper extends CustomClipper<Path> {
  final Rect cropRect;
  _OutsideCropClipper({required this.cropRect});

  @override
  Path getClip(Size size) {
    final path = Path()..fillType = PathFillType.evenOdd;
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    path.addRect(cropRect);
    return path;
  }

  @override
  bool shouldReclip(covariant _OutsideCropClipper oldClipper) =>
      oldClipper.cropRect != cropRect;
}

class CropFramePainter extends CustomPainter {
  final Rect cropRect;
  final double handleFeedback; // 0 = idle, 1 = actively dragging

  CropFramePainter({required this.cropRect, this.handleFeedback = 0});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      cropRect,
      Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    _drawGrid(canvas, cropRect, handleFeedback);
    _drawCornerHandles(canvas, cropRect, handleFeedback);
  }

  void _drawGrid(Canvas canvas, Rect rect, double feedback) {
    if (feedback <= 0.01) return;
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.5 * feedback)
          ..strokeWidth = 1;
    for (int i = 1; i < 3; i++) {
      final dx = rect.left + rect.width * i / 3;
      canvas.drawLine(Offset(dx, rect.top), Offset(dx, rect.bottom), paint);
      final dy = rect.top + rect.height * i / 3;
      canvas.drawLine(Offset(rect.left, dy), Offset(rect.right, dy), paint);
    }
  }

  void _drawCornerHandles(Canvas canvas, Rect rect, double feedback) {
    final dotRadius = 5.0 + 2.0 * feedback;
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ];

    for (final corner in corners) {
      if (feedback > 0.01) {
        final glowPaint =
            Paint()
              ..color = const Color(0xFF00CED1).withOpacity(0.55 * feedback)
              ..maskFilter = MaskFilter.blur(
                BlurStyle.normal,
                6 + 6 * feedback,
              );
        canvas.drawCircle(corner, dotRadius + 4, glowPaint);
      }
      canvas.drawCircle(
        corner,
        dotRadius,
        Paint()..color = const Color(0xFF00CED1),
      );
      canvas.drawCircle(
        corner,
        dotRadius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CropFramePainter oldDelegate) =>
      oldDelegate.cropRect != cropRect ||
      oldDelegate.handleFeedback != handleFeedback;
}
