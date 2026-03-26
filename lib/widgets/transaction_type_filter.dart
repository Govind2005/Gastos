import 'package:flutter/material.dart';

class TransactionTypeFilter extends StatefulWidget {
  final String? value; // null = All
  final ValueChanged<String?> onChanged;

  const TransactionTypeFilter({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<TransactionTypeFilter> createState() => _TransactionTypeFilterState();
}

class _TransactionTypeFilterState extends State<TransactionTypeFilter> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  final options = [
    ['All', null, Colors.grey],
    ['Manual', 'manual', Colors.blue],
    ['SMS', 'sms', Colors.purple],
  ];

  void _toggle() {
    _isOpen ? _close() : _open();
  }

  void _open() {
    _overlayEntry = _createOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _close() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlay() {
    return OverlayEntry(
      builder: (context) => Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _close,
          child: Stack(
            children: [
              CompositedTransformFollower(
                link: _link,
                offset: const Offset(0, 40),
                showWhenUnlinked: false,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    color: Colors.transparent,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 120,
                        maxWidth: 180,
                      ),
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: options.map((opt) {
                            final label = opt[0] as String;
                            final val = opt[1] as String?;
                            final color = opt[2] as Color;
                            final selected = widget.value == val;

                            return InkWell(
                              onTap: () {
                                widget.onChanged(val);
                                _close();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                color: selected
                                    ? color.withOpacity(0.35)
                                    : Colors.transparent,
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    CircleAvatar(
                                      radius: 7,
                                      backgroundColor: color,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _label() {
    switch (widget.value) {
      case 'manual':
        return 'Manual';
      case 'sms':
        return 'SMS';
      default:
        return 'All';
    }
  }

  Color _color() {
    switch (widget.value) {
      case 'manual':
        return Colors.blue.shade400;
      case 'sms':
        return Colors.purple.shade400;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 subtle label ABOVE the button
          Text(
            'TYPE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6),

          CompositedTransformTarget(
            link: _link,
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _color(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _label(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _isOpen
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
