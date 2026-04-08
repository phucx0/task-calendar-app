import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/app_colors.dart';

class PriorityPopupMenu extends StatefulWidget {
  final Function(int?) onSelected;
  final int? currentPriority;

  const PriorityPopupMenu({
    super.key,
    required this.onSelected,
    this.currentPriority,
  });

  @override
  State<PriorityPopupMenu> createState() => _PriorityPopupMenuState();
}

class _PriorityPopupMenuState extends State<PriorityPopupMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  static const _colors = {
    1: Colors.red,
    2: Colors.orange,
    3: Colors.amber,
    4: Colors.green,
    5: Colors.blue,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 120),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    _controller.forward();
    setState(() => _isOpen = true);
  }

  Future<void> _closeMenu() async {
    await _controller.reverse();
    _removeOverlay();
    setState(() => _isOpen = false);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _select(int? priority) {
    widget.onSelected(priority);
    _closeMenu();
  }

  OverlayEntry _buildOverlayEntry() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeMenu,
        child: Stack(
          children: [
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              followerAnchor: Alignment.topRight,  // anchor popup từ top-right
              targetAnchor: Alignment.bottomRight, // bám vào bottom-right của flag
              offset: const Offset(0, 4),          // gap nhỏ
              child: FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  alignment: Alignment.topRight,
                  child: _buildPopupCard()
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopupCard() {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.greyLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._colors.entries.map((e) => _FlagButton(
              priority: e.key,
              color: e.value,
              isSelected: widget.currentPriority == e.key,
              onTap: () => _select(e.key),
            )),
            const SizedBox(width: 4),
            Container(width: 0.5, height: 20, color: AppColors.greyLight),
            const SizedBox(width: 4),
            // Clear button
            GestureDetector(
              onTap: () => _select(null),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final priority = widget.currentPriority;
    return CompositedTransformTarget(
      link: _layerLink,
      child: IconButton(
        onPressed: _toggle,
        icon: Icon(
          priority != null ? Icons.flag : Icons.flag_outlined,
          size: 20,
          color: priority != null ? _colors[priority] : Colors.grey,
        ),
      ),
    );
  }
}

class _FlagButton extends StatefulWidget {
  final int priority;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FlagButton({
    required this.priority,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_FlagButton> createState() => _FlagButtonState();
}

class _FlagButtonState extends State<_FlagButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: (_hovering || widget.isSelected)
                ? widget.color.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            widget.isSelected ? Icons.flag : Icons.flag_outlined,
            size: 18,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}