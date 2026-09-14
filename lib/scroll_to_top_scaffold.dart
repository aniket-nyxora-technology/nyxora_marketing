import 'package:flutter/material.dart';

class ScrollToTopScaffold extends StatefulWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final ScrollController? scrollController;

  const ScrollToTopScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.scrollController,
  });

  @override
  State<ScrollToTopScaffold> createState() => _ScrollToTopScaffoldState();
}

class _ScrollToTopScaffoldState extends State<ScrollToTopScaffold> {
  late final ScrollController _internalScrollController;
  ScrollController get _effectiveController => widget.scrollController ?? _internalScrollController;
  bool _showBackToTopButton = false;

  @override
  void initState() {
    super.initState();
    _internalScrollController = ScrollController();
    _effectiveController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (!_effectiveController.hasClients) return;
    bool show = _effectiveController.offset > 300;
    if (show != _showBackToTopButton) {
      setState(() {
        _showBackToTopButton = show;
      });
    }
  }

  @override
  void didUpdateWidget(ScrollToTopScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_scrollListener);
      widget.scrollController?.addListener(_scrollListener);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_scrollListener);
    _internalScrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_effectiveController.hasClients) {
      _effectiveController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor ?? const Color(0xFFF8FAFC),
      appBar: widget.appBar,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if ((notification.metrics.pixels > 300) != _showBackToTopButton) {
            setState(() {
              _showBackToTopButton = notification.metrics.pixels > 300;
            });
          }
          return false;
        },
        child: widget.body,
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
        mini: true,
        backgroundColor: const Color(0xFF005F60),
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _scrollToTop,
        child: const Icon(Icons.arrow_upward_rounded, size: 20),
      )
          : null,
    );
  }
}