import 'package:flutter/widgets.dart';

/// The Diwan logo: the door in a speech bubble, optionally with the app's name.
///
/// This is painted for a dark background, such as [DiwanCanvas].
class DiwanLogo extends StatelessWidget {
  const DiwanLogo({super.key, required this.height, this.showName = true});

  final double height;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final width = showName ? _LogoPainter.fullWidth : _LogoPainter.markWidth;
    return Semantics(
      image: true,
      label: 'Diwan',
      child: CustomPaint(
        size: Size(height * width / _LogoPainter.height, height),
        painter: _LogoPainter(showName: showName)));
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.showName});

  final bool showName;

  static const height = 108.0;
  static const markWidth = 106.16;
  static const fullWidth = 447.05;

  static const _color = Color(0xffffffff);
  static const _doorColor = Color(0xff1f7a54);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / height);
    canvas.drawPath(_bubble, Paint()..color = _color);
    canvas.drawPath(_door, Paint()..color = _doorColor);
    if (showName) canvas.drawPath(_name, Paint()..color = _color);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => showName != oldDelegate.showName;

  static final _bubble = Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(23.63, 4) ..lineTo(82.53, 4)
    ..cubicTo(93.37, 4, 102.16, 12.79, 102.16, 23.63) ..lineTo(102.16, 67.8)
    ..cubicTo(102.16, 78.65, 93.37, 87.44, 82.53, 87.44) ..lineTo(36.5, 87.44)
    ..lineTo(16.82, 103.58) ..quadraticBezierTo(16.31, 104, 15.66, 104)
    ..quadraticBezierTo(13.82, 104, 13.82, 102.16) ..lineTo(13.82, 84.81)
    ..cubicTo(7.95, 81.41, 4, 75.07, 4, 67.8) ..lineTo(4, 23.63)
    ..cubicTo(4, 12.79, 12.79, 4, 23.63, 4) ..close() ..moveTo(70.63, 48.5)
    ..quadraticBezierTo(70.38, 48.05, 69.93, 47.79)
    ..quadraticBezierTo(69.13, 47.34, 68.5, 47.52)
    ..quadraticBezierTo(67.88, 47.69, 67.43, 48.5) ..lineTo(56.38, 68.13)
    ..quadraticBezierTo(56.15, 68.55, 56.15, 69.03)
    ..quadraticBezierTo(56.15, 70.87, 57.99, 70.87) ..lineTo(80.07, 70.87)
    ..quadraticBezierTo(80.56, 70.87, 80.98, 70.63)
    ..quadraticBezierTo(82.58, 69.73, 81.68, 68.13) ..close() ..moveTo(38.73, 48.5)
    ..quadraticBezierTo(38.48, 48.05, 38.03, 47.79)
    ..quadraticBezierTo(37.23, 47.34, 36.6, 47.52)
    ..quadraticBezierTo(35.98, 47.69, 35.52, 48.5) ..lineTo(24.48, 68.13)
    ..quadraticBezierTo(24.25, 68.55, 24.25, 69.03)
    ..quadraticBezierTo(24.25, 70.87, 26.09, 70.87) ..lineTo(48.17, 70.87)
    ..quadraticBezierTo(48.65, 70.87, 49.07, 70.63)
    ..quadraticBezierTo(49.88, 70.18, 50.05, 69.56)
    ..quadraticBezierTo(50.23, 68.93, 49.78, 68.13) ..close();

  static final _door = Path()
    ..moveTo(54.68, 17.82) ..lineTo(65.73, 37.45)
    ..quadraticBezierTo(66.18, 38.26, 66, 38.88)
    ..quadraticBezierTo(65.83, 39.51, 65.03, 39.96)
    ..quadraticBezierTo(64.6, 40.2, 64.12, 40.2) ..lineTo(42.04, 40.2)
    ..quadraticBezierTo(40.2, 40.2, 40.2, 38.36)
    ..quadraticBezierTo(40.2, 37.87, 40.43, 37.45) ..lineTo(51.48, 17.82)
    ..quadraticBezierTo(51.93, 17.02, 52.55, 16.84)
    ..quadraticBezierTo(53.18, 16.67, 53.98, 17.12)
    ..quadraticBezierTo(54.43, 17.37, 54.68, 17.82) ..close();

  static final _name = Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(132.16, 96) ..lineTo(132.16, 12) ..lineTo(159.97, 12)
    ..quadraticBezierTo(168.67, 12, 176.27, 15.27)
    ..quadraticBezierTo(183.88, 18.54, 189.65, 24.33)
    ..quadraticBezierTo(195.43, 30.12, 198.7, 37.71)
    ..quadraticBezierTo(201.97, 45.3, 201.97, 54)
    ..quadraticBezierTo(201.97, 62.7, 198.7, 70.29)
    ..quadraticBezierTo(195.43, 77.88, 189.65, 83.67)
    ..quadraticBezierTo(183.88, 89.46, 176.27, 92.73)
    ..quadraticBezierTo(168.67, 96, 159.97, 96) ..close() ..moveTo(368.61, 36)
    ..lineTo(381.09, 36) ..lineTo(381.09, 96) ..lineTo(368.58, 96)
    ..lineTo(368.05, 87.29) ..quadraticBezierTo(365.42, 91.89, 360.94, 94.73)
    ..quadraticBezierTo(356.47, 97.56, 350.34, 97.56)
    ..quadraticBezierTo(343.69, 97.56, 337.89, 95.06)
    ..quadraticBezierTo(332.1, 92.55, 327.69, 88.14)
    ..quadraticBezierTo(323.29, 83.72, 320.81, 77.92)
    ..quadraticBezierTo(318.34, 72.12, 318.34, 65.47)
    ..quadraticBezierTo(318.34, 59.02, 320.73, 53.37)
    ..quadraticBezierTo(323.12, 47.72, 327.39, 43.44)
    ..quadraticBezierTo(331.65, 39.15, 337.27, 36.74)
    ..quadraticBezierTo(342.89, 34.32, 349.32, 34.32)
    ..quadraticBezierTo(355.82, 34.32, 360.83, 37.28)
    ..quadraticBezierTo(365.84, 40.24, 369.14, 44.9) ..close() ..moveTo(258.18, 96)
    ..lineTo(245.71, 96) ..lineTo(225.64, 36) ..lineTo(237.86, 36)
    ..lineTo(252.04, 78.14) ..lineTo(266.1, 36) ..lineTo(278.65, 36)
    ..lineTo(292.71, 78.14) ..lineTo(306.82, 36) ..lineTo(319.08, 36)
    ..lineTo(299, 96) ..lineTo(286.5, 96) ..lineTo(272.31, 53.59) ..close()
    ..moveTo(144.64, 83.52) ..lineTo(159.97, 83.52)
    ..quadraticBezierTo(166.03, 83.52, 171.37, 81.23)
    ..quadraticBezierTo(176.71, 78.94, 180.79, 74.88)
    ..quadraticBezierTo(184.88, 70.82, 187.18, 65.47)
    ..quadraticBezierTo(189.49, 60.12, 189.49, 54)
    ..quadraticBezierTo(189.49, 47.88, 187.18, 42.54)
    ..quadraticBezierTo(184.88, 37.21, 180.79, 33.13)
    ..quadraticBezierTo(176.7, 29.06, 171.38, 26.77)
    ..quadraticBezierTo(166.06, 24.48, 159.97, 24.48) ..lineTo(144.64, 24.48)
    ..close() ..moveTo(443.05, 58.35) ..lineTo(443.05, 96) ..lineTo(430.57, 96)
    ..lineTo(430.57, 61.46) ..quadraticBezierTo(430.57, 57.43, 428.6, 54.14)
    ..quadraticBezierTo(426.64, 50.84, 423.35, 48.89)
    ..quadraticBezierTo(420.07, 46.94, 416.06, 46.94)
    ..quadraticBezierTo(412.05, 46.94, 408.74, 48.89)
    ..quadraticBezierTo(405.43, 50.84, 403.48, 54.14)
    ..quadraticBezierTo(401.52, 57.43, 401.52, 61.46) ..lineTo(401.52, 96)
    ..lineTo(389.04, 96) ..lineTo(389.02, 36) ..lineTo(401.5, 36)
    ..lineTo(401.52, 42.37) ..quadraticBezierTo(404.63, 38.65, 409.19, 36.48)
    ..quadraticBezierTo(413.76, 34.32, 419.02, 34.32)
    ..quadraticBezierTo(425.67, 34.32, 431.12, 37.56)
    ..quadraticBezierTo(436.58, 40.79, 439.81, 46.25)
    ..quadraticBezierTo(443.05, 51.7, 443.05, 58.35) ..close()
    ..moveTo(350.04, 85.52) ..quadraticBezierTo(355.31, 85.52, 359.27, 82.9)
    ..quadraticBezierTo(363.22, 80.27, 365.42, 75.82)
    ..quadraticBezierTo(367.62, 71.37, 367.62, 66)
    ..quadraticBezierTo(367.62, 60.52, 365.4, 56.09)
    ..quadraticBezierTo(363.19, 51.66, 359.23, 49.05)
    ..quadraticBezierTo(355.27, 46.44, 350.04, 46.44)
    ..quadraticBezierTo(344.8, 46.44, 340.49, 49.07)
    ..quadraticBezierTo(336.18, 51.7, 333.66, 56.14)
    ..quadraticBezierTo(331.13, 60.59, 331.13, 66.02)
    ..quadraticBezierTo(331.13, 71.44, 333.72, 75.87)
    ..quadraticBezierTo(336.31, 80.3, 340.62, 82.91)
    ..quadraticBezierTo(344.93, 85.52, 350.04, 85.52) ..close() ..moveTo(207.88, 36)
    ..lineTo(220.36, 36) ..lineTo(220.36, 96) ..lineTo(207.88, 96) ..close()
    ..moveTo(214.2, 27.31) ..quadraticBezierTo(211.37, 27.31, 209.44, 25.44)
    ..quadraticBezierTo(207.51, 23.56, 207.51, 20.77)
    ..quadraticBezierTo(207.51, 17.98, 209.44, 16.1)
    ..quadraticBezierTo(211.37, 14.21, 214.18, 14.21)
    ..quadraticBezierTo(216.92, 14.21, 218.84, 16.1)
    ..quadraticBezierTo(220.76, 17.98, 220.76, 20.77)
    ..quadraticBezierTo(220.76, 23.56, 218.89, 25.44)
    ..quadraticBezierTo(217.01, 27.31, 214.2, 27.31) ..close();
}
