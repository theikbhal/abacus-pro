import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AbacusWidget extends StatefulWidget {
  final double height;
  final int numberOfRods;
  final bool interactive;
  final List<int>? initialValues;
  final Function(int rodIndex, bool isHeaven, int newValue)? onBeadMoved;

  const AbacusWidget({
    super.key,
    this.height = 200,
    this.numberOfRods = 4,
    this.interactive = true,
    this.initialValues,
    this.onBeadMoved,
  });

  @override
  State<AbacusWidget> createState() => _AbacusWidgetState();
}

class _AbacusWidgetState extends State<AbacusWidget>
    with SingleTickerProviderStateMixin {
  late List<_RodState> _rods;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _initRods();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animateRods();
  }

  void _initRods() {
    _rods = List.generate(widget.numberOfRods, (i) {
      final initialValue = widget.initialValues != null &&
              i < widget.initialValues!.length
          ? widget.initialValues![i]
          : 0;
      return _RodState(
        index: i,
        initialValue: initialValue,
        rodValue: initialValue,
      );
    });
  }

  void _animateRods() {
    _animController.forward(from: 0);
    setState(() {});
  }

  void setValue(int rodIndex, int value) {
    if (rodIndex < 0 || rodIndex >= _rods.length) return;
    _rods[rodIndex].rodValue = value;
    setState(() {});
  }

  void setNumber(int number) {
    for (int i = widget.numberOfRods - 1; i >= 0; i--) {
      final placeValue = pow(10, widget.numberOfRods - 1 - i).toInt();
      final digit = (number ~/ placeValue) % 10;
      setValue(i, digit);
    }
  }

  int get currentNumber {
    int total = 0;
    for (int i = 0; i < _rods.length; i++) {
      final placeValue = pow(10, widget.numberOfRods - 1 - i).toInt();
      total += _rods[i].rodValue * placeValue;
    }
    return total;
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.abacusFrame.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.abacusFrame.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFrame(),
          SizedBox(
            height: widget.height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(widget.numberOfRods, (i) => _buildRod(i)),
            ),
          ),
          _buildFrame(),
        ],
      ),
    );
  }

  Widget _buildFrame() {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.abacusFrame,
            AppColors.abacusRod,
            AppColors.abacusFrame,
          ],
        ),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildRod(int rodIndex) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rodHeight = constraints.maxHeight;
        final beadSize = rodHeight / 8;
        final heavenSectionHeight = rodHeight * 0.35;
        final earthSectionHeight = rodHeight * 0.65;

        return GestureDetector(
          onTapUp: widget.interactive ? (details) => _toggleBead(rodIndex) : null,
          child: SizedBox(
            width: beadSize * 1.5,
            child: Stack(
              children: [
                _buildRodLine(rodHeight),
                ..._buildHeavenBeads(rodIndex, heavenSectionHeight, beadSize),
                ..._buildEarthBeads(rodIndex, heavenSectionHeight, earthSectionHeight, beadSize),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRodLine(double height) {
    return Center(
      child: Container(
        width: 3,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.abacusRod,
              AppColors.abacusRod.withValues(alpha: 0.5),
              AppColors.abacusRod,
            ],
          ),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  List<Widget> _buildHeavenBeads(
      int rodIndex, double sectionHeight, double beadSize) {
    final rod = _rods[rodIndex];
    final isActive = rod.rodValue >= 5;
    final beadY = isActive ? sectionHeight - beadSize - 4 : 4.0;

    return [
      Positioned(
        top: beadY,
        left: 0,
        right: 0,
        child: _Bead(
          size: beadSize,
          active: isActive,
          color: AppColors.abacusBeadHeaven,
          shadowColor: AppColors.abacusBeadHeavenShadow,
          label: '5',
        ),
      ),
    ];
  }

  List<Widget> _buildEarthBeads(
      int rodIndex, double heavenHeight, double earthHeight, double beadSize) {
    final rod = _rods[rodIndex];
    final activeCount = rod.rodValue >= 5 ? rod.rodValue - 5 : rod.rodValue;
    final beadSpacing = (earthHeight - beadSize * 4 - 8) / 3;
    final baseY = heavenHeight + 4;

    return List.generate(4, (i) {
      final isActive = i < activeCount;
      final beadY = baseY + (3 - i) * (beadSize + beadSpacing);

      return Positioned(
        top: beadY,
        left: 0,
        right: 0,
        child: _Bead(
          size: beadSize,
          active: isActive,
          color: AppColors.abacusBeadEarth,
          shadowColor: AppColors.abacusBeadEarthShadow,
          label: '${i + 1}',
        ),
      );
    });
  }

  void _toggleBead(int rodIndex) {
    final rod = _rods[rodIndex];
    if (rod.rodValue < 5) {
      rod.rodValue = rod.rodValue == 4 ? 5 : rod.rodValue + 1;
    } else {
      rod.rodValue = rod.rodValue == 9 ? 0 : rod.rodValue + 1;
    }

    widget.onBeadMoved?.call(
      rodIndex,
      rod.rodValue >= 5,
      rod.rodValue,
    );
    setState(() {});
  }
}

class _RodState {
  final int index;
  final int initialValue;
  int rodValue;

  _RodState({
    required this.index,
    required this.initialValue,
    required this.rodValue,
  });
}

class _Bead extends StatelessWidget {
  final double size;
  final bool active;
  final Color color;
  final Color shadowColor;
  final String label;

  const _Bead({
    required this.size,
    required this.active,
    required this.color,
    required this.shadowColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: size * 1.3,
      height: size,
      decoration: BoxDecoration(
        color: active ? color : color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: shadowColor.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(2, 3),
                ),
              ]
            : null,
        border: !active
            ? Border.all(
                color: color.withValues(alpha: 0.3),
                width: 1.5,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: active
          ? Text(
              ' ',
              style: TextStyle(
                fontSize: size * 0.3,
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
  }
}
