import 'package:flutter/material.dart';

class LikeAnimaiton extends StatefulWidget {
final Widget child;
final bool isAnimating;
final Duration duration;
final VoidCallback? onEnd;
final bool smallLike;

const LikeAnimaiton({
super.key,
required this.child,
required this.isAnimating,
required this.duration,
this.onEnd,
required this.smallLike,
});

@override
State<LikeAnimaiton> createState() => _LikeAnimaitonState();
}

class _LikeAnimaitonState extends State<LikeAnimaiton>
with SingleTickerProviderStateMixin {
late AnimationController controller;
late Animation<double> scale;

@override
void initState() {
// TODO: implement initState
super.initState();
controller = AnimationController(
vsync: this,
duration: Duration(milliseconds: widget.duration.inMilliseconds ~/ 2),
);
scale = Tween<double>(begin: 1, end: 1.2).animate(controller);
}

@override
void didUpdateWidget(covariant LikeAnimaiton oldWidget) {
// TODO: implement didUpdateWidget
super.didUpdateWidget(oldWidget);
if (widget.isAnimating != oldWidget.isAnimating) {
startAnimating();
}
}

startAnimating() async {
if (widget.isAnimating || widget.smallLike) {
await controller.forward();
await controller.reverse();
// Removed the additional delay for a snappier feel for smallLike
// if (widget.smallLike) {
// await Future.delayed(const Duration(milliseconds: 200));
// }


if (widget.onEnd != null) {
widget.onEnd!();
}
}
}


@override
void dispose() {
// TODO: implement dispose
super.dispose();
controller.dispose();
}

@override
Widget build(BuildContext context) {
return ScaleTransition(scale: scale, child: widget.child);
}
}