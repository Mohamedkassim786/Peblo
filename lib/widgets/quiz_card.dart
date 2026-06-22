import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuizCard extends StatefulWidget {
  final String option;
  final bool isCorrect;
  final VoidCallback onCorrect;

  const QuizCard({
    super.key,
    required this.option,
    required this.isCorrect,
    required this.onCorrect,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  bool _isWrong = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(_shakeController)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _isWrong = false;
          });
        }
      });
  }

  void _handleTap() {
    if (widget.isCorrect) {
      HapticFeedback.lightImpact();
      widget.onCorrect();
    } else {
      HapticFeedback.vibrate();
      setState(() {
        _isWrong = true;
      });
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shakeOffset = _shakeAnimation.value > 0
        ? math.sin(_shakeAnimation.value * math.pi * 6) * 8.0
        : 0.0;

    final borderColor = widget.isCorrect
        ? const Color(0xFF4ECDC4)
        : _isWrong
            ? Colors.redAccent
            : const Color(0xFF4ECDC4);

    return Transform.translate(
      offset: Offset(shakeOffset, 0),
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          decoration: BoxDecoration(
            color: _isWrong ? const Color.fromRGBO(255, 82, 82, 0.1) : const Color.fromRGBO(78, 205, 196, 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.option,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _isWrong ? Colors.redAccent : const Color(0xFF037F7A),
                  ),
                ),
              ),
              Icon(
                widget.isCorrect ? Icons.check_circle : Icons.circle,
                color: widget.isCorrect ? const Color(0xFF4ECDC4) : Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
