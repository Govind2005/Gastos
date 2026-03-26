import 'package:flutter/material.dart';

class TransactionConfirmFilter extends StatefulWidget {
  final bool? value; // null = All
  final ValueChanged<bool?> onChanged;

  const TransactionConfirmFilter({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<TransactionConfirmFilter> createState() =>
      _TransactionConfirmFilterState();
}

class _TransactionConfirmFilterState extends State<TransactionConfirmFilter> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  final options = [
    ['All', null, Colors.grey.shade600],
    ['Confirmed', true, Colors.green.shade300],
    ['Unconfirmed', false, Colors.orange.shade300],
  ];

  void _toggleOverlay() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _showOverlay() {
    _overlayEntry = _createOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlay() {
    return OverlayEntry(
      builder: (context) =>
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeOverlay,
              behavior: HitTestBehavior.translucent,
              child: Stack(
                children: [
                  CompositedTransformFollower(
                    link: _link,
                    showWhenUnlinked: false,
                    offset: const Offset(0, 40),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Material(
                        color: Colors.transparent,
                        child: ConstrainedBox(
                          constraints:
                          const BoxConstraints(minWidth: 120, maxWidth: 200),
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: options.map((opt) {
                                final label = opt[0] as String;
                                final val = opt[1] as bool?;
                                final color = opt[2] as Color;
                                final selected = widget.value == val;

                                return InkWell(
                                  onTap: () {
                                    widget.onChanged(val);
                                    _removeOverlay();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    color: selected
                                        ? color.withOpacity(0.7)
                                        : color.withOpacity(0.4),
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
                                          radius: 8,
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

  String _currentLabel() {
    if (widget.value == true) return 'Confirmed';
    if (widget.value == false) return 'Unconfirmed';
    return 'All';
  }

  Color _currentColor() {
    if (widget.value == true) return Colors.green.shade300;
    if (widget.value == false) return Colors.orange.shade300;
    return Colors.grey.shade600;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), // same as TYPE
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end, // same as TYPE
        children: [
          // 🔹 subtle label ABOVE the button
          Text(
            'STATUS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6), // same spacing as TYPE

          // Button aligned to right
          Align(
            alignment: Alignment.centerRight,
            child: CompositedTransformTarget(
              link: _link,
              child: GestureDetector(
                onTap: _toggleOverlay,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _currentColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentLabel(),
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
          ),
        ],
      ),
    );
  }
}
