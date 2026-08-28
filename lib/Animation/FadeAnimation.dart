import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class FadeAnimation extends StatelessWidget {
  final double delay;
  final Widget child;

  FadeAnimation(this.delay, this.child);

  @override
  Widget build(BuildContext context) {
    final tween = MovieTween()
      ..scene(
        begin: Duration.zero,
        end: Duration(milliseconds: 500),
        curve: Curves.easeOut,
      ).tween('opacity', Tween<double>(begin: 0.0, end: 1.0))
      ..scene(
        begin: Duration.zero,
        end: Duration(milliseconds: 500),
        curve: Curves.easeOut,
      ).tween('translateY', Tween<double>(begin: -30.0, end: 0.0));


    return CustomAnimationBuilder<Movie>(
      control: Control.play, // Untuk memulai animasi otomatis
      delay: Duration(milliseconds: (500 * delay).round()),
      duration: tween.duration,
      tween: tween,
      builder: (context, value, child) => Opacity(
        opacity: value.get('opacity'),
        child: Transform.translate(
          offset: Offset(0, value.get('translateY')),
          child: child,
        ),
      ),
      child: child,
    );

  }
}