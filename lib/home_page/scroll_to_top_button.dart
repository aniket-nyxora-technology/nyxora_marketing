import 'package:flutter/material.dart';

class ScrollToTopFab extends StatefulWidget {
  final ScrollController scrollController;
  final double threshold;
  final double bottomOffset;
  final double? rightOffset;
  final double? leftOffset;
  final bool useSafeArea;
  final String tooltip;

  const ScrollToTopFab({
    super.key,
    required this.scrollController,
    this.threshold = 200.0,
    this.bottomOffset = 20.0,
    this.rightOffset = 16.0,
    this.leftOffset,
    this.useSafeArea = true,
    this.tooltip = 'Scroll to Top',
  });

  @override
  State<ScrollToTopFab> createState() => _ScrollToTopFabState();
}

class _ScrollToTopFabState extends State<ScrollToTopFab> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.scrollController.hasClients) {
        _handleScroll();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ScrollToTopFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_handleScroll);
      widget.scrollController.addListener(_handleScroll);
    }
  }

  void _handleScroll() {
    if (!widget.scrollController.hasClients) return;
    final isScrolled = widget.scrollController.offset > widget.threshold;
    if (isScrolled != _isVisible) {
      setState(() {
        _isVisible = isScrolled;
      });
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  void _scrollToTop() {
    if (!widget.scrollController.hasClients) return;
    widget.scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = widget.useSafeArea ? MediaQuery.paddingOf(context).bottom : 0.0;
    return Positioned(
      bottom: widget.bottomOffset + safeBottom,
      right: widget.rightOffset,
      left: widget.leftOffset,
      child: AnimatedScale(
        scale: _isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _isVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 180),
          child: Material(
            color: Colors.transparent,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.6),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _isVisible ? _scrollToTop : null,
              customBorder: const CircleBorder(),
              child: Tooltip(
                message: widget.tooltip,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF60A5FA), Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF60A5FA).withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
