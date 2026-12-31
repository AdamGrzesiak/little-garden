import 'package:flame/components.dart';

/// Configures the responsive isometric camera for the Little Garden diorama.
abstract final class GardenCameraConfig {
  /// Logical diorama dimensions designed to fit cleanly in 55-60% screen height
  /// across mobile portrait aspect ratios.
  static const double viewportWidth = 410;
  static const double viewportHeight = 520;

  static CameraComponent create({required World world}) {
    final camera = CameraComponent.withFixedResolution(
      world: world,
      width: viewportWidth,
      height: viewportHeight,
    );
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.position = Vector2(0, -10);
    return camera;
  }
}
