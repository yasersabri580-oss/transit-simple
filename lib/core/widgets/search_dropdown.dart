import 'package:transit/core/helper/search_normalization.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'primitives/app_indicators.dart';

// ============================================================================
// search_dropdown.dart
//
// A production-ready searchable dropdown for Flutter that:
//   • Uses ONE text field as both the trigger and the search input
//   • Opens an overlay panel (no Navigator push) directly below the field
//   • Filters items live as the user types
//   • Shows an animated empty-state when nothing matches
//   • Supports leading icons, subtitles, and dividers per item
//   • Fully keyboard-navigable (↑ ↓ Enter Escape)
//   • Respects reduced-motion via MediaQuery
//   • Works in forms (FormField variant included)
//   • ✅ When reopened after a selection, shows the FULL list (not filtered
//     down to just the selected label) with the selected item highlighted
//     and scrolled into view.
//   • ✅ FIX: The overlay panel is now keyboard-aware. It measures the real
//     visible space above/below the field (screen height minus the
//     on-screen keyboard's viewInsets.bottom), flips to open ABOVE the
//     field when there isn't enough room below, shrinks its max height to
//     whatever space is actually free, and re-measures live as the
//     keyboard animates open/closed (via WidgetsBindingObserver.
//     didChangeMetrics). It also scrolls the field into view when the
//     keyboard opens so it isn't hidden behind it.
//
// Usage – basic
// ─────────────
// SearchDropdown<String>(
//   label: 'Calendar',
//   hint: 'Choose a calendar…',
//   items: calendarEntries
//     .map((e) => SearchDropdownItem(value: e.value, label: e.label))
//     .toList(),
//   onChanged: (val) => setState(() => _calendar = val),
// )
//
// Usage – form field
// ──────────────────
// SearchDropdownField<String>(
//   label: 'Calendar',
//   items: [...],
//   validator: (v) => v == null ? 'Required' : null,
//   onSaved: (v) => _formData.calendar = v!,
// )
// ============================================================================

// ─── Data model ──────────────────────────────────────────────────────────────

class SearchDropdownItem<T> {
  const SearchDropdownItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.tone,
    this.badge,
    this.badgeTone,
    this.enabled = true,
    this.searchTerms,
  });

  final T value;

  /// Primary text shown in the list and selected chip.
  final String label;

  /// Optional secondary line shown only in the list panel.
  final String? subtitle;

  /// Optional leading icon shown in the list panel.
  final IconData? icon;
  final AppStatusTone? tone;
  final String? badge;
  final AppStatusTone? badgeTone;
  final bool enabled;

  /// Extra words to match against when searching (in addition to [label]).
  final List<String>? searchTerms;

  bool matches(String query) {
    final q = normalizeSearchText(query);
    final searchable = normalizeSearchText(
      [label, subtitle ?? '', ...?searchTerms].join(' '),
    );
    return q.split(RegExp(r'\s+')).every(searchable.contains);
  }
}

// ─── Controller ──────────────────────────────────────────────────────────────

/// Optional external controller for the [SearchDropdown].
class SearchDropdownController<T> extends ChangeNotifier {
  T? _value;
  T? get value => _value;

  void setValue(T? value) {
    if (_value == value) return;
    _value = value;
    notifyListeners();
  }

  void clear() => setValue(null);
}

// ─── Main widget ─────────────────────────────────────────────────────────────

class SearchDropdown<T> extends StatefulWidget {
  const SearchDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint = 'Search…',
    this.initialValue,
    this.controller,
    this.focusNode,
    this.labelAbove = false,
    this.labelAction,
    this.isRequired = false,
    this.retainSelectionOnSearch = false,
    this.enabled = true,
    this.maxPanelHeight = 300,
    this.emptyText = 'No results found',
    this.clearable = true,
    this.prefixIcon,
    this.errorText,
    this.onSearchChanged,
    this.isLoading = false,
    this.loadErrorText,
    this.retryLabel = 'Retry',
    this.onRetry,
    this.onLoadMore,
    this.hasMore = false,
    this.clearTooltip = 'Clear',
    this.openTooltip = 'Open',
    this.closeTooltip = 'Close',
  });

  final List<SearchDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String hint;
  final T? initialValue;
  final SearchDropdownController<T>? controller;
  final FocusNode? focusNode;
  final bool labelAbove;
  final Widget? labelAction;
  final bool isRequired;
  final bool retainSelectionOnSearch;
  final bool enabled;
  final double maxPanelHeight;
  final String emptyText;
  final bool clearable;
  final IconData? prefixIcon;
  final String? errorText;
  final ValueChanged<String>? onSearchChanged;
  final bool isLoading;
  final String? loadErrorText;
  final String retryLabel;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final bool hasMore;
  final String clearTooltip;
  final String openTooltip;
  final String closeTooltip;

  @override
  State<SearchDropdown<T>> createState() => _SearchDropdownState<T>();
}

class _SearchDropdownState<T> extends State<SearchDropdown<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _anchorKey = GlobalKey();
  final _textController = TextEditingController();
  ScrollPosition? _anchorScrollPosition;

  final _ownedFocusNode = FocusNode();
  FocusNode get _textFieldFocusNode => widget.focusNode ?? _ownedFocusNode;

  // Scroll controller for the overlay list, so we can jump to the selected
  // item when the panel reopens with a full (unfiltered) list.
  final _listScrollController = ScrollController();

  // Rough single-row height used to estimate scroll offset. Matches
  // _DropdownTile's vertical padding (12+12) + ~20px text line height.
  static const double _estimatedTileHeight = 44.0;

  // Minimum comfortable panel height (below which we prefer flipping to
  // the other side rather than squeezing into a sliver of space).
  static const double _minPreferredPanelHeight = 140.0;

  // Gap kept between the field and the panel, and between the panel and
  // the screen/keyboard edge.
  static const double _panelGap = 8.0;

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  bool _overlayRebuildQueued = false;
  bool _openQueued = false;
  T? _selectedValue;
  int _hoveredIndex = -1;
  List<SearchDropdownItem<T>> _filtered = [];
  bool _isSettingSelection =
      false; // flag to avoid clearing selection on our own text change

  // Whether the panel is currently rendered ABOVE the field instead of
  // below it. Recomputed every time the overlay is (re)built so it always
  // reflects the live amount of space left by the keyboard.
  bool _panelAbove = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _selectedValue = widget.initialValue ?? widget.controller?.value;
    _filtered = widget.items;

    // Sync the text field with initial selection (if any)
    final selected = _selectedItem;
    if (selected != null) {
      _isSettingSelection = true;
      _textController.text = selected.label;
      _isSettingSelection = false;
    }

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    widget.controller?.addListener(_onControllerChange);
    _textController.addListener(_onSearch);
    _textFieldFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _anchorScrollPosition?.removeListener(_refreshOverlay);
    _removeOverlay();
    _textController.dispose();
    _textFieldFocusNode.removeListener(_onFocusChange);
    _ownedFocusNode.dispose();
    _listScrollController.dispose();
    _animController.dispose();
    widget.controller?.removeListener(_onControllerChange);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (identical(position, _anchorScrollPosition)) return;
    _anchorScrollPosition?.removeListener(_refreshOverlay);
    _anchorScrollPosition = position;
    position?.addListener(_refreshOverlay);
  }

  @override
  void didUpdateWidget(covariant SearchDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        _selectedValue != widget.initialValue) {
      _selectedValue = widget.initialValue;
      final selected = _selectedItem;
      _isSettingSelection = true;
      _textController.text = selected?.label ?? '';
      _isSettingSelection = false;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode).removeListener(_onFocusChange);
      _textFieldFocusNode.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChange);
      widget.controller?.addListener(_onControllerChange);
    }
    if (oldWidget.items != widget.items ||
        oldWidget.isLoading != widget.isLoading ||
        oldWidget.loadErrorText != widget.loadErrorText) {
      final previous = oldWidget.items
          .where((i) => i.value == _selectedValue)
          .firstOrNull;
      final selected = _selectedItem;
      if (selected != null &&
          (!_isOpen || _textController.text == previous?.label)) {
        _isSettingSelection = true;
        _textController.text = selected.label;
        _isSettingSelection = false;
      }
      final query = selected != null && _textController.text == selected.label
          ? ''
          : _textController.text;
      _filtered = widget.items.where((item) => item.matches(query)).toList();
      _refreshOverlay();
    }
  }

  // ✅ Fired whenever the window metrics change — most notably when the
  // on-screen keyboard slides up or down. We re-measure and re-lay-out the
  // overlay (position + max height + above/below side) so it never ends up
  // hidden underneath the keyboard.
  @override
  void didChangeMetrics() {
    if (!_isOpen) return;
    // Wait a frame so MediaQuery.viewInsets has settled to its new value
    // before we measure against it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen) return;
      _refreshOverlay();
    });
  }

  // Overlay entries are siblings of the anchor route, not descendants of
  // didUpdateWidget. Refreshing them synchronously in build is forbidden.
  void _refreshOverlay() {
    final entry = _overlayEntry;
    if (entry == null || !_isOpen) return;
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      entry.markNeedsBuild();
      return;
    }
    if (_overlayRebuildQueued) return;
    _overlayRebuildQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overlayRebuildQueued = false;
      if (mounted && _isOpen && identical(entry, _overlayEntry)) {
        entry.markNeedsBuild();
      }
    });
  }

  void _onControllerChange() {
    setState(() {
      _selectedValue = widget.controller?.value;
      final selected = _selectedItem;
      _isSettingSelection = true;
      _textController.text = selected?.label ?? '';
      _isSettingSelection = false;
    });
  }

  void _onFocusChange() {
    if (!mounted) return;
    if (_textFieldFocusNode.hasFocus && !_isOpen) {
      _open();
      // Make sure the field (and therefore the panel anchored to it) is
      // actually visible once the keyboard finishes animating in — if the
      // field is near the bottom of a scroll view the keyboard would
      // otherwise cover it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      });
    } else if (!_textFieldFocusNode.hasFocus) {
      _close();
    }
  }

  void _onSearch() {
    // If we're programmatically setting text (e.g., after selection), skip.
    if (_isSettingSelection) return;

    final q = _textController.text;
    widget.onSearchChanged?.call(q);
    setState(() {
      _filtered = widget.items.where((i) => i.matches(q)).toList();
      _hoveredIndex = _filtered.isEmpty ? -1 : 0;
    });

    // If the text no longer matches the selected item, clear selection.
    if (_selectedValue != null && !widget.retainSelectionOnSearch) {
      final selected = _selectedItem;
      if (selected == null || selected.label != q) {
        _selectedValue = null;
        widget.controller?.setValue(null);
        widget.onChanged(null);
      }
    }

    // Auto-open the overlay when the user starts typing.
    if (!_isOpen && q.isNotEmpty) {
      _open();
    }

    _refreshOverlay();
  }

  SearchDropdownItem<T>? get _selectedItem {
    if (_selectedValue == null) return null;
    try {
      return widget.items.firstWhere((i) => i.value == _selectedValue);
    } catch (_) {
      return null;
    }
  }

  // ── Layout measurement ──────────────────────────────────────────────────

  /// Computes where the panel should go given the current keyboard state.
  /// Returns the anchor's global offset/size plus the resolved side
  /// ("above" or "below"), the max height available on that side, and the
  /// vertical screen coordinate to anchor the panel to.
  _PanelLayout _measurePanelLayout(BuildContext ctx) {
    final renderBox =
        _anchorKey.currentContext!.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    final mq = MediaQuery.of(ctx);
    final screenHeight = mq.size.height;
    final keyboardHeight = mq.viewInsets.bottom;
    final topSafeArea = mq.padding.top + mq.viewInsets.top;
    final bottomSafeArea = mq.padding.bottom;

    // The lowest visible pixel on screen once the keyboard (and any
    // bottom safe-area/notch) is accounted for.
    final visibleBottomEdge = screenHeight - keyboardHeight - bottomSafeArea;

    final spaceBelow =
        (visibleBottomEdge - (offset.dy + size.height) - _panelGap).clamp(
          0.0,
          double.infinity,
        );
    final spaceAbove = (offset.dy - topSafeArea - _panelGap).clamp(
      0.0,
      double.infinity,
    );

    // Prefer below unless there truly isn't enough room for a usable list
    // AND there's more room above — this is what keeps the panel from
    // sliding under the keyboard when the field sits near the bottom of
    // the visible area.
    final bool panelAbove =
        spaceBelow < _minPreferredPanelHeight && spaceAbove > spaceBelow;

    final double available = panelAbove ? spaceAbove : spaceBelow;
    final double maxHeight = available.clamp(0.0, widget.maxPanelHeight);

    return _PanelLayout(
      offset: offset,
      size: size,
      above: panelAbove,
      maxHeight: maxHeight == 0 ? _minPreferredPanelHeight : maxHeight,
      screenHeight: screenHeight,
    );
  }

  // ── Overlay lifecycle ───────────────────────────────────────────────────────

  void _open() {
    if (!mounted || _isOpen || !widget.enabled) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (_openQueued) return;
      _openQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openQueued = false;
        if (mounted && _textFieldFocusNode.hasFocus) _open();
      });
      return;
    }

    final bool reducedMotion = MediaQuery.of(context).disableAnimations;
    if (reducedMotion) _animController.value = 1;

    // ✅ Key fix: if a selection is already made and the field text is still
    // just the selected item's label (i.e. the user hasn't typed a new
    // search yet), open with the FULL, unfiltered list instead of filtering
    // by the label — otherwise the list collapses to ~1 matching item.
    final selected = _selectedItem;
    final bool textIsUnmodifiedSelection =
        selected != null && _textController.text == selected.label;
    final String effectiveQuery = textIsUnmodifiedSelection
        ? ''
        : _textController.text;

    _filtered = widget.items.where((i) => i.matches(effectiveQuery)).toList();

    // Highlight the selected item in the reopened list (if present).
    _hoveredIndex = textIsUnmodifiedSelection
        ? _filtered.indexWhere((i) => i.value == _selectedValue)
        : -1;

    // Figure out up-front whether we'll open above or below so the slide
    // animation direction matches (sliding "in" from the side the panel
    // actually appears on reads much better than always sliding down).
    final layout = _measurePanelLayout(context);
    _panelAbove = layout.above;
    _slideAnim = Tween<Offset>(
      begin: _panelAbove ? const Offset(0, 0.04) : const Offset(0, -0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _isOpen = true;

    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    _animController.forward(from: 0);
    setState(() {});

    // Scroll the selected item into view once the overlay has laid out.
    if (textIsUnmodifiedSelection && _hoveredIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isOpen || !_listScrollController.hasClients) return;
        final targetOffset =
            (_hoveredIndex * _estimatedTileHeight) -
            (widget.maxPanelHeight / 2) +
            (_estimatedTileHeight / 2);
        _listScrollController.jumpTo(
          targetOffset.clamp(
            0.0,
            _listScrollController.position.maxScrollExtent,
          ),
        );
      });
    }
  }

  void _close() {
    if (!_isOpen) return;
    _isOpen = false;
    // Detach immediately before another modal takes focus. A reverse().then
    // callback used to remove a NEW entry if the selector reopened quickly.
    _removeOverlay();
    _animController.stop();
    if (widget.retainSelectionOnSearch) {
      _isSettingSelection = true;
      _textController.text = _selectedItem?.label ?? '';
      _isSettingSelection = false;
    }
    if (mounted) setState(() {});
  }

  void _removeOverlay() {
    final entry = _overlayEntry;
    _overlayEntry = null;
    if (entry != null) {
      entry.remove();
      entry.dispose();
    }
  }

  void _toggle() => _isOpen ? _close() : _open();

  void _select(SearchDropdownItem<T> item) {
    if (!item.enabled) return;
    setState(() => _selectedValue = item.value);
    widget.controller?.setValue(item.value);
    widget.onChanged(item.value);

    _isSettingSelection = true;
    _textController.text = item.label;
    _isSettingSelection = false;

    _close();
    _textFieldFocusNode.unfocus();
  }

  void _clearSelection() {
    setState(() => _selectedValue = null);
    widget.controller?.setValue(null);
    widget.onChanged(null);
    _isSettingSelection = true;
    _textController.clear();
    _isSettingSelection = false;
    _textFieldFocusNode.requestFocus();
  }

  // ── Keyboard navigation ─────────────────────────────────────────────────────

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        if (!_isOpen) {
          _open();
        } else if (_filtered.isNotEmpty) {
          setState(() {
            _hoveredIndex = (_hoveredIndex + 1).clamp(0, _filtered.length - 1);
          });
          _refreshOverlay();
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        if (_filtered.isNotEmpty) {
          setState(() {
            _hoveredIndex = (_hoveredIndex - 1).clamp(0, _filtered.length - 1);
          });
          _refreshOverlay();
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (_isOpen && _hoveredIndex >= 0 && _hoveredIndex < _filtered.length) {
          _select(_filtered[_hoveredIndex]);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _close();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  // ── Overlay builder ─────────────────────────────────────────────────────────

  OverlayEntry _buildOverlay() {
    return OverlayEntry(
      builder: (ctx) {
        // Re-measured on every build (including the rebuilds triggered by
        // didChangeMetrics whenever the keyboard opens/closes/resizes), so
        // the panel always reflects the currently visible space.
        final layout = _measurePanelLayout(ctx);
        _panelAbove = layout.above;

        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final radius = theme.inputDecorationTheme.border is OutlineInputBorder
            ? (theme.inputDecorationTheme.border as OutlineInputBorder)
                  .borderRadius
                  .topLeft
                  .x
            : 12.0;

        final panelChild = Material(
          elevation: 2,
          shadowColor: cs.shadow.withOpacity(0.15),
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: cs.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: layout.maxHeight),
            child: widget.isLoading && _filtered.isEmpty
                ? const _LoadingState()
                : widget.loadErrorText != null && _filtered.isEmpty
                ? _ErrorState(
                    text: widget.loadErrorText!,
                    retryLabel: widget.retryLabel,
                    onRetry: widget.onRetry,
                  )
                : _filtered.isEmpty
                ? _EmptyState(text: widget.emptyText, theme: theme)
                : StatefulBuilder(
                    builder: (_, setOverlayState) {
                      return ListView.builder(
                        controller: _listScrollController,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        itemCount: _filtered.length + (widget.hasMore ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == _filtered.length) {
                            return Padding(
                              padding: const EdgeInsets.all(8),
                              child: TextButton(
                                onPressed: widget.isLoading
                                    ? null
                                    : widget.onLoadMore,
                                child: widget.isLoading
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(widget.retryLabel),
                              ),
                            );
                          }
                          final item = _filtered[i];
                          final isSelected = item.value == _selectedValue;
                          final isHovered = i == _hoveredIndex;
                          return _DropdownTile(
                            item: item,
                            isSelected: isSelected,
                            isHovered: isHovered,
                            theme: theme,
                            onTap: item.enabled ? () => _select(item) : null,
                            onHover: (h) {
                              if (h) {
                                _hoveredIndex = i;
                                setOverlayState(() {});
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        );

        final animatedPanel = FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(position: _slideAnim, child: panelChild),
        );

        return Stack(
          children: [
            // Dismiss barrier – tap outside closes the overlay
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _close();
                  _textFieldFocusNode.unfocus();
                },
              ),
            ),
            // ✅ Anchored from the top when there's room below the field,
            // or from the bottom (i.e. flipped above the field) when the
            // keyboard has eaten into the space below. Anchoring with
            // `bottom` instead of `top` when flipped means the panel grows
            // upward from just above the field, so it can never end up
            // rendered underneath the keyboard.
            if (!layout.above)
              Positioned(
                left: layout.offset.dx,
                top: layout.offset.dy + layout.size.height + _panelGap,
                width: layout.size.width,
                child: animatedPanel,
              )
            else
              Positioned(
                left: layout.offset.dx,
                bottom: layout.screenHeight - layout.offset.dy + _panelGap,
                width: layout.size.width,
                child: animatedPanel,
              ),
          ],
        );
      },
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final hasError = widget.errorText != null;

    final bool hasText = _textController.text.isNotEmpty;
    final bool showClear = widget.clearable && widget.enabled && hasText;

    return Focus(
      onKeyEvent: _handleKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.labelAbove && widget.label != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isRequired ? '${widget.label} *' : widget.label!,
                    style: tt.labelLarge,
                  ),
                ),
                if (widget.labelAction != null) ...[
                  const SizedBox(width: 8),
                  Flexible(flex: 2, child: widget.labelAction!),
                ],
              ],
            ),
            const SizedBox(height: 6),
          ],
          // The combined search / trigger field
          TextField(
            key: _anchorKey,
            controller: _textController,
            focusNode: _textFieldFocusNode,
            onTap: () {
              if (!_isOpen) _open();
            },
            // Overlay rows sit outside the TextField's tap region. Let their
            // tap finish before changing focus; _select closes the panel.
            onTapOutside: (_) {
              if (!_isOpen) _textFieldFocusNode.unfocus();
            },
            enabled: widget.enabled,
            style: tt.bodyMedium?.copyWith(
              color: widget.enabled
                  ? cs.onSurface
                  : cs.onSurface.withOpacity(0.38),
            ),
            decoration: InputDecoration(
              label: widget.labelAbove || widget.label == null
                  ? null
                  : Text(
                      widget.isRequired ? '${widget.label} *' : widget.label!,
                    ),
              hintText: widget.hint,
              hintStyle: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant.withOpacity(0.6),
              ),
              isDense: false,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Padding(
                      // Give the leading icon its own breathing room so it
                      // doesn't crowd the typed text.
                      padding: const EdgeInsetsDirectional.only(
                        start: 4,
                        end: 2,
                      ),
                      child: Icon(
                        widget.prefixIcon,
                        size: 18,
                        color: _isOpen ? cs.primary : cs.onSurfaceVariant,
                      ),
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
              // Clear + chevron, each with a proper tappable hit area and
              // clear separation from each other and from the field edge.
              suffixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showClear) ...[
                      _SuffixIconButton(
                        key: const ValueKey('search-clear'),
                        icon: Icons.close_rounded,
                        tooltip: widget.clearTooltip,
                        iconColor: cs.onSurfaceVariant,
                        onTap: _clearSelection,
                      ),
                      // Visual gap between clear and chevron so they don't
                      // read as one cramped cluster.
                      const SizedBox(width: 2),
                    ],
                    _SuffixIconButton(
                      key: const ValueKey('search-toggle'),
                      icon: Icons.keyboard_arrow_down_rounded,
                      tooltip: _isOpen
                          ? widget.closeTooltip
                          : widget.openTooltip,
                      iconColor: _isOpen ? cs.primary : cs.onSurfaceVariant,
                      onTap: _toggle,
                      rotated: _isOpen,
                    ),
                  ],
                ),
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              // Styling that mimics the previous trigger chip
              filled: true,
              fillColor: theme.inputDecorationTheme.fillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_borderRadius(theme)),
                borderSide: BorderSide(
                  color: hasError
                      ? cs.error
                      : theme.inputDecorationTheme.border?.borderSide.color ??
                            Colors.transparent,
                  width: _isOpen ? 2 : 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_borderRadius(theme)),
                borderSide: BorderSide(
                  color:
                      theme.inputDecorationTheme.border?.borderSide.color ??
                      Colors.transparent,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_borderRadius(theme)),
                borderSide: BorderSide(color: cs.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_borderRadius(theme)),
                borderSide: BorderSide(color: cs.error, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_borderRadius(theme)),
                borderSide: BorderSide(color: cs.error, width: 2),
              ),
            ),
          ),

          // Error text
          if (hasError) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.error_outline_rounded, size: 14, color: cs.error),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.errorText!,
                    style: tt.labelSmall?.copyWith(color: cs.error),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  double _borderRadius(ThemeData theme) {
    return 12;
  }
}

/// Result of measuring where/how big the overlay panel should be for the
/// current frame's keyboard/layout state.
class _PanelLayout {
  const _PanelLayout({
    required this.offset,
    required this.size,
    required this.above,
    required this.maxHeight,
    required this.screenHeight,
  });

  final Offset offset;
  final Size size;
  final bool above;
  final double maxHeight;
  final double screenHeight;
}

// ─── Suffix icon button ─────────────────────────────────────────────────────
//
// A small, self-contained tappable icon with a generous hit area (36x36,
// meeting the common 32–44px touch-target guidance) and a subtle hover/press
// state, used for both the clear (×) and chevron controls. Previously these
// were bare Icon widgets wrapped directly in a GestureDetector with only a
// few px of padding — easy to mis-tap and visually cramped against each
// other. This gives each control its own padded, rounded hit zone.

class _SuffixIconButton extends StatefulWidget {
  const _SuffixIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.iconColor,
    this.tooltip,
    this.rotated = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  final String? tooltip;
  final bool rotated;

  @override
  State<_SuffixIconButton> createState() => _SuffixIconButtonState();
}

class _SuffixIconButtonState extends State<_SuffixIconButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 32,
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: _hovering
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.06)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: AnimatedRotation(
            turns: widget.rotated ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: Icon(
              widget.icon,
              size: widget.icon == Icons.close_rounded ? 16 : 22,
              color: widget.iconColor,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip == null) return button;
    // Keep suffix actions in their own semantics boundary. Tooltip's overlay
    // traversal node must not merge twice into an editable TextField when its
    // message changes from Close to Choose after selection (Flutter 3.44).
    return Semantics(
      container: true,
      button: true,
      label: widget.tooltip!,
      child: Tooltip(
        message: widget.tooltip!,
        excludeFromSemantics: true,
        child: button,
      ),
    );
  }
}

// ─── Dropdown tile ────────────────────────────────────────────────────────────

class _DropdownTile<T> extends StatelessWidget {
  const _DropdownTile({
    required this.item,
    required this.isSelected,
    required this.isHovered,
    required this.theme,
    required this.onTap,
    required this.onHover,
  });

  final SearchDropdownItem<T> item;
  final bool isSelected;
  final bool isHovered;
  final ThemeData theme;
  final VoidCallback? onTap;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final tone = item.tone;
    final toneBackground = switch (tone) {
      AppStatusTone.success => cs.tertiaryContainer,
      AppStatusTone.danger => cs.errorContainer,
      _ => null,
    };
    final toneForeground = switch (tone) {
      AppStatusTone.success => cs.onTertiaryContainer,
      AppStatusTone.danger => cs.onErrorContainer,
      _ => null,
    };
    final bgColor =
        toneBackground ??
        (isSelected
            ? cs.primaryContainer
            : isHovered
            ? cs.onSurface.withOpacity(0.06)
            : Colors.transparent);
    final foreground =
        toneForeground ?? (isSelected ? cs.onPrimaryContainer : cs.onSurface);

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: toneBackground == null
                ? null
                : BorderRadius.circular(12),
            border: toneBackground == null
                ? null
                : Border.all(
                    color: isSelected ? cs.primary : bgColor,
                    width: isSelected ? 1.5 : 1,
                  ),
          ),
          margin: toneBackground == null
              ? null
              : const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          // Consistent vertical rhythm regardless of whether a subtitle is
          // present, plus a touch more horizontal padding so text doesn't
          // sit flush against the panel edge.
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              // Leading icon
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 18,
                  color:
                      toneForeground ??
                      (isSelected
                          ? cs.onPrimaryContainer
                          : cs.onSurfaceVariant),
                ),
                const SizedBox(width: 14),
              ],
              // Label + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      style: tt.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle!,
                        style: tt.bodySmall?.copyWith(
                          color: toneForeground ?? cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.badge case final badge?) ...[
                const SizedBox(width: 8),
                AppStatusBadge(
                  label: badge,
                  tone: item.badgeTone ?? AppStatusTone.neutral,
                ),
              ],
              // Selection checkmark
              if (isSelected) ...[
                const SizedBox(width: 8),
                Icon(Icons.check_rounded, size: 18, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text, required this.theme});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 32,
            color: cs.onSurfaceVariant.withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: tt.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Form field variant ───────────────────────────────────────────────────────

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.text,
    required this.retryLabel,
    this.onRetry,
  });

  final String text;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: cs.error),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ],
      ),
    );
  }
}

/// Drop-in replacement for [SearchDropdown] that integrates with [Form].
///
/// ```dart
/// SearchDropdownField<String>(
///   label: 'Calendar type',
///   items: [...],
///   validator: (v) => v == null ? 'Please select a calendar' : null,
///   onSaved: (v) => _model.calendar = v!,
/// )
/// ```
class SearchDropdownField<T> extends FormField<T> {
  SearchDropdownField({
    super.key,
    required List<SearchDropdownItem<T>> items,
    String? label,
    String hint = 'Search…',
    super.initialValue,
    bool isRequired = false,
    super.enabled,
    double maxPanelHeight = 300,
    String emptyText = 'No results found',
    bool clearable = false,
    IconData? prefixIcon,
    super.validator,
    super.onSaved,
    ValueChanged<T?>? onChanged,
    AutovalidateMode super.autovalidateMode =
        AutovalidateMode.onUserInteraction,
  }) : super(
         builder: (field) {
           return SearchDropdown<T>(
             items: items,
             label: label,
             hint: hint,
             initialValue: field.value,
             isRequired: isRequired,
             enabled: enabled,
             maxPanelHeight: maxPanelHeight,
             emptyText: emptyText,
             clearable: clearable,
             prefixIcon: prefixIcon,
             errorText: field.errorText,
             onChanged: (val) {
               field.didChange(val);
               onChanged?.call(val);
             },
           );
         },
       );
}
