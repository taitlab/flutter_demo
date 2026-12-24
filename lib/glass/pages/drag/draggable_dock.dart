import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// DraggableDock 页面状态。
enum DraggableDockStatus {
  /// A 完全展开，覆盖 B。
  expanded,

  /// 用户正在拖动 A。
  dragging,

  /// A 已经停靠在底部。
  docked,

  /// A 正在关闭。
  dismissing,

  /// A 已关闭。
  dismissed,
}

/// DraggableDock 外部控制器。
///
/// 不需要 GlobalKey，也不暴露内部 State。
class DraggableDockController {
  VoidCallback? _expand;
  VoidCallback? _dock;
  VoidCallback? _toggle;
  VoidCallback? _dismiss;
  VoidCallback? _reset;

  bool _attached = false;

  /// 注册到当前 Dock 的纵向滚动控制器。
  ///
  /// 多个 ListView / CustomScrollView 可以注册到同一个 DockController，
  /// Dock 会根据 ScrollNotification 判断当前触发事件的 Scrollable 是否
  /// 已注册，并读取其实时滚动边界。
  final Set<ScrollController> _scrollControllers = <ScrollController>{};

  bool get isAttached => _attached;

  /// 注册一个由 A 页面内部 Scrollable 使用的 ScrollController。
  ///
  /// 页面销毁或不再使用时，应调用 [unregisterScrollController]。
  void registerScrollController(ScrollController controller) {
    _scrollControllers.add(controller);
  }

  /// 取消注册 ScrollController。
  void unregisterScrollController(ScrollController controller) {
    _scrollControllers.remove(controller);
  }

  /// 当前通知是否来自已注册的 Scrollable。
  ///
  /// 不能用 notification.metrics 与 ScrollPosition 做 identical 比较：
  /// Flutter 发出的部分通知使用的是 ScrollMetrics 快照，并非 position 本身。
  /// 使用 Scrollable 的 notificationContext 识别实际滚动组件。
  /// 没有显式注册任何控制器时，保留自动识别行为，兼容原有用法。
  bool _acceptsNotification(ScrollNotification notification) {
    if (_scrollControllers.isEmpty) return true;

    for (final controller in _scrollControllers) {
      if (!controller.hasClients) continue;
      for (final position in controller.positions) {
        if (identical(
          position.context.notificationContext,
          notification.context,
        )) {
          return true;
        }
      }
    }
    return false;
  }

  /// 展开 A，覆盖 B。
  void expand() => _expand?.call();

  /// 将 A 停靠到底部。
  void dock() => _dock?.call();

  /// 切换展开 / 停靠。
  void toggle() => _toggle?.call();

  /// 关闭 A。
  void dismiss() => _dismiss?.call();

  /// 恢复 A。
  void reset() => _reset?.call();

  void _attach({
    required VoidCallback expand,
    required VoidCallback dock,
    required VoidCallback toggle,
    required VoidCallback dismiss,
    required VoidCallback reset,
  }) {
    _expand = expand;
    _dock = dock;
    _toggle = toggle;
    _dismiss = dismiss;
    _reset = reset;
    _attached = true;
  }

  void _detach() {
    _expand = null;
    _dock = null;
    _toggle = null;
    _dismiss = null;
    _reset = null;
    _attached = false;
  }
}

/// A 页面下拉停靠组件。
///
/// 页面结构：
///
/// Stack
///  ├── B 页面（底层）
///  │
///  └── A 页面（上层）
///       ├── 完全展开：覆盖 B
///       ├── 拖动中：实时跟随手指
///       └── 停靠：位于屏幕底部，露出 B
///
/// 主要特性：
/// - 普通区域可拖动。
/// - 支持 ListView、CustomScrollView、PageView 等 Scrollable。
/// - 纵向列表到顶部后继续下拉可接管 Dock。
/// - 横向 PageView 保留左右翻页手势。
/// - 支持快速滑动和位置阈值吸附。
/// - 支持停靠后继续下拉关闭。
/// - 支持外部 Controller。
/// - 支持动态容器尺寸和 dockHeight。
/// - 支持关闭淡出动画。
/// - 动画过程中允许用户重新接管。
class DraggableDock extends StatefulWidget {
  const DraggableDock({
    super.key,
    required this.pageA,
    required this.pageB,
    this.pageC,
    this.controller,
    this.dockHeight = 100,
    this.initialDocked = false,
    this.enableDismiss = false,
    this.animationDuration = const Duration(milliseconds: 280),
    this.dismissDuration = const Duration(milliseconds: 220),
    this.velocityThreshold = 500,
    this.dismissDistance = 90,
    this.topRadius = 24,
    this.bScale = 0.92,
    this.enableHandleTap = false,
    this.dragAnywhere = true,
    this.dragAtScrollTop = true,
    this.dragHandleBuilder,
    this.onStatusChanged,
    this.onDismissed,
    this.backgroundColor = Colors.black,
    this.pageAMaskColor = Colors.white,
    this.clipBehavior = Clip.hardEdge,
  }) : assert(dockHeight >= 0),
       assert(topRadius >= 0),
       assert(bScale > 0 && bScale <= 1),
       assert(velocityThreshold >= 0),
       assert(dismissDistance >= 0);

  /// 上层页面。
  final Widget pageA;

  /// 下层页面。
  final Widget pageB;

  final Widget? pageC;

  /// 外部控制器。
  final DraggableDockController? controller;

  /// A 停靠时自身保留的高度。
  final double dockHeight;

  /// 初始是否停靠。
  final bool initialDocked;

  /// 是否允许停靠后继续下拉关闭 A。
  final bool enableDismiss;

  /// 展开和停靠动画时间。
  final Duration animationDuration;

  /// 关闭动画时间。
  final Duration dismissDuration;

  /// 快速滑动判定阈值，单位 px/s。
  final double velocityThreshold;

  /// 停靠后继续下拉的关闭距离。
  final double dismissDistance;

  /// A 页面顶部圆角。
  final double topRadius;

  /// B 页面完全露出时的缩放比例。
  ///
  /// 例如 0.92 表示 B 缩小至 92%。
  final double bScale;

  /// 是否允许点击拖动区域切换状态。
  final bool enableHandleTap;

  /// 是否整个 A 页面都可以拖动。
  ///
  /// false 时仅顶部手柄区域可以拖动。
  final bool dragAnywhere;

  /// 纵向 Scrollable 到达顶部后继续下拉，
  /// 是否将越过顶部边界的剩余拖动距离交给 Dock。
  ///
  /// 支持 ListView、GridView、CustomScrollView、纵向 PageView。
  /// 到达底部后继续上拉仍由列表处理；横向 PageView 的翻页手势不会被拦截。
  ///
  /// 仅在 dragAnywhere=true 时生效，以保留 dragAnywhere=false
  /// 时“只有手柄可以拖动”的原有语义。
  final bool dragAtScrollTop;

  /// 自定义拖动手柄。
  ///
  /// 默认显示指示条。
  final WidgetBuilder? dragHandleBuilder;

  /// 状态变化回调。
  final ValueChanged<DraggableDockStatus>? onStatusChanged;

  /// A 页面关闭完成回调。
  final VoidCallback? onDismissed;

  /// 背景颜色。
  final Color backgroundColor;

  /// A 页面遮罩颜色。
  final Color pageAMaskColor;

  /// 裁剪方式。
  final Clip clipBehavior;

  @override
  State<DraggableDock> createState() => _DraggableDockState();
}

class _DraggableDockState extends State<DraggableDock>
    with TickerProviderStateMixin {
  // ============================================================
  // Layout
  // ============================================================

  double _containerHeight = 0;

  double _maxOffset = 0;

  double _offset = 0;

  bool _initialized = false;

  // ============================================================
  // Status
  // ============================================================

  DraggableDockStatus _status = DraggableDockStatus.expanded;

  bool _dismissed = false;

  bool get _isBusy =>
      _status == DraggableDockStatus.dismissing ||
      _status == DraggableDockStatus.dismissed;

  // ============================================================
  // Gesture
  // ============================================================

  bool _dragStartedDocked = false;

  // ============================================================
  // Scrollable handoff
  // ============================================================

  /// 当前由哪个 Scrollable 触发 Dock 接管。
  ///
  /// ListView、CustomScrollView、PageView 都通过 ScrollNotification
  /// 统一识别，不要求调用方提供 ScrollController。
  BuildContext? _activeScrollContext;

  bool _scrollHandoffActive = false;

  bool _scrollHandoffUsesBouncing = false;

  /// ClampingScrollPhysics 下累计的顶部 overscroll。
  double _scrollOverscroll = 0;

  /// BouncingScrollPhysics 下上一次观察到的顶部越界距离。
  double _bouncingOverscroll = 0;

  /// 本次 Scrollable 手势开始时 Dock 的位置。
  double _scrollStartOffset = 0;

  // ============================================================
  // Docked raw-pointer drag
  // ============================================================

  int? _dockPointer;
  Offset? _dockPointerDownPosition;
  Offset? _dockPointerLastPosition;
  VelocityTracker? _dockVelocityTracker;
  ScrollHoldController? _dockScrollHold;
  bool _dockPointerDragActive = false;
  bool _dockPointerAxisResolved = false;
  bool _dockPointerIsVertical = false;

  // ============================================================
  // Snap animation
  // ============================================================

  late final AnimationController _motionController;

  double _motionStart = 0;

  double _motionEnd = 0;

  // ============================================================
  // Dismiss animation
  // ============================================================

  late final AnimationController _dismissController;

  // ============================================================
  // Layout synchronization
  // ============================================================

  bool _layoutUpdateScheduled = false;

  int _snapRequestId = 0;

  /// 当前 Scrollable 已经把本次手势交给 Dock。
  bool _scrollHandoffUsesPointer = false;

  /// 原始 Pointer 序列是否已经结束。
  bool _dockPointerSequenceEnded = false;

  @override
  void initState() {
    super.initState();

    _motionController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..addStatusListener(_handleMotionStatus);

    _dismissController =
        AnimationController(vsync: this, duration: widget.dismissDuration)
          ..addListener(_handleDismissTick)
          ..addStatusListener(_handleDismissStatus);

    _attachController();
  }

  @override
  void didUpdateWidget(covariant DraggableDock oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      _attachController();
    }

    if (oldWidget.animationDuration != widget.animationDuration) {
      _motionController.duration = widget.animationDuration;
    }

    if (oldWidget.dismissDuration != widget.dismissDuration) {
      _dismissController.duration = widget.dismissDuration;
    }

    if (oldWidget.dockHeight != widget.dockHeight ||
        oldWidget.initialDocked != widget.initialDocked) {
      _scheduleLayoutUpdate();
    }
  }

  void _attachController() {
    widget.controller?._attach(
      expand: expand,
      dock: dock,
      toggle: toggle,
      dismiss: dismiss,
      reset: reset,
    );
  }

  @override
  void dispose() {
    _dockScrollHold?.cancel();
    _dockScrollHold = null;
    widget.controller?._detach();

    _motionController.dispose();
    _dismissController.dispose();

    super.dispose();
  }

  // ============================================================
  // Layout
  // ============================================================

  double _calculateMaxOffset(double height) {
    return (height - widget.dockHeight).clamp(0.0, height).toDouble();
  }

  void _scheduleLayoutUpdate() {
    if (_layoutUpdateScheduled) return;

    _layoutUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _layoutUpdateScheduled = false;

      if (!mounted || _dismissed) return;

      final height = _containerHeight;

      if (height <= 0) return;

      final newMaxOffset = _calculateMaxOffset(height);

      if (!_initialized) {
        _initialized = true;
        _maxOffset = newMaxOffset;
        _offset = widget.initialDocked ? newMaxOffset : 0;
        _setStatus(
          widget.initialDocked
              ? DraggableDockStatus.docked
              : DraggableDockStatus.expanded,
        );
        return;
      }

      if ((_maxOffset - newMaxOffset).abs() < 0.01) return;

      _motionController.stop();

      final wasDocked = (_offset - _maxOffset).abs() < 1.0;

      _maxOffset = newMaxOffset;

      if (wasDocked) {
        _offset = newMaxOffset;
        _motionStart = newMaxOffset;
        _motionEnd = newMaxOffset;
      } else {
        _offset = _offset.clamp(0.0, newMaxOffset).toDouble();
        _motionStart = _offset;
        _motionEnd = _offset;
      }

      if (_status != DraggableDockStatus.dragging) {
        _setStatus(
          wasDocked ? DraggableDockStatus.docked : DraggableDockStatus.expanded,
        );
      }

      if (mounted) setState(() {});
    });
  }

  // ============================================================
  // Status
  // ============================================================

  void _setStatus(DraggableDockStatus status) {
    if (_status == status) return;

    _status = status;

    widget.onStatusChanged?.call(status);
  }

  // ============================================================
  // Snap animation
  // ============================================================

  void _handleMotionStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;

    _offset = _motionEnd;

    if (_offset <= 0.5) {
      _offset = 0;
      _setStatus(DraggableDockStatus.expanded);
    } else {
      _offset = _maxOffset;
      _setStatus(DraggableDockStatus.docked);
    }

    _dragStartedDocked = false;
  }

  void _snapTo(double target) {
    if (_isBusy || !_initialized) return;

    target = target.clamp(0.0, _maxOffset).toDouble();

    final requestId = ++_snapRequestId;

    _motionController.stop();

    if ((_offset - target).abs() < 0.5) {
      _offset = target;

      _setStatus(
        target == 0 ? DraggableDockStatus.expanded : DraggableDockStatus.docked,
      );

      _dragStartedDocked = false;

      if (mounted) {
        setState(() {});
      }
      return;
    }

    _motionStart = _offset;
    _motionEnd = target;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || requestId != _snapRequestId || _isBusy) {
        return;
      }

      _motionController.forward(from: 0);
    });

    // 确保当前帧之后执行回调。
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // ============================================================
  // Scrollable handoff
  // ============================================================

  bool _isVerticalForwardScroll(ScrollMetrics metrics) {
    return metrics.axis == Axis.vertical &&
        metrics.axisDirection == AxisDirection.down;
  }

  bool _isAtScrollTop(ScrollMetrics metrics) {
    return metrics.pixels <= metrics.minScrollExtent + 0.5;
  }

  bool _isRegisteredScrollable(ScrollNotification notification) {
    return widget.controller?._acceptsNotification(notification) ?? true;
  }

  /// 仅将 Scrollable 在顶部继续下拉时越过边界的剩余手势映射到 Dock。
  ///
  /// 顶部继续下拉：正值，A 向下移动。
  /// 底部边界不参与 Dock 接管。

  bool _isSameActiveScrollable(ScrollNotification notification) {
    return _scrollHandoffActive &&
        identical(notification.context, _activeScrollContext);
  }

  void _beginScrollHandoff(
    ScrollNotification notification, {
    bool usesBouncing = false,
  }) {
    if (_isBusy || !_initialized || _scrollHandoffActive) return;

    ++_snapRequestId;

    // 停止正在执行的吸附动画。
    _motionController.stop();

    _scrollHandoffActive = true;
    _scrollHandoffUsesBouncing = usesBouncing;
    _activeScrollContext = notification.context;

    _scrollStartOffset = _offset;
    _scrollOverscroll = 0;
    _bouncingOverscroll = 0;

    _dragStartedDocked = (_offset - _maxOffset).abs() < 1.0;

    // ScrollNotification 触发时，PointerDown 已经发生。
    // 这里直接接管当前 Pointer 序列，不重新创建手势。
    if (_dockPointer != null) {
      _scrollHandoffUsesPointer = true;
      _dockPointerDragActive = true;
      _dockPointerAxisResolved = true;
      _dockPointerIsVertical = true;

      // 暂停当前 Scrollable 的滚动活动。
      _dockScrollHold?.cancel();
      _dockScrollHold = _holdScrollableAt(
        _dockPointerLastPosition ?? _dockPointerDownPosition!,
      );
    } else {
      _scrollHandoffUsesPointer = false;
    }

    _setStatus(DraggableDockStatus.dragging);
  }

  void _setScrollHandoffOffset(double overscroll) {
    if (!_scrollHandoffActive || _isBusy) return;

    double maxDragOffset = _maxOffset;

    if (widget.enableDismiss && _dragStartedDocked) {
      maxDragOffset += _containerHeight * 0.6;
    }

    final nextOffset = (_scrollStartOffset + overscroll)
        .clamp(0.0, maxDragOffset)
        .toDouble();

    if ((nextOffset - _offset).abs() < 0.1) return;

    setState(() {
      _offset = nextOffset;
    });
  }

  void _handleClampingOverscroll(OverscrollNotification notification) {
    if (!_isSameActiveScrollable(notification) ||
        notification.dragDetails == null) {
      return;
    }

    // 原始 Pointer 已接管后，不再重复累计 ScrollNotification 位移。
    if (_scrollHandoffUsesPointer) return;

    final metrics = notification.metrics;

    if (notification.overscroll < 0 && _isAtScrollTop(metrics)) {
      _scrollOverscroll += -notification.overscroll;
    } else {
      return;
    }

    _setScrollHandoffOffset(_scrollOverscroll);
  }

  void _handleScrollUpdate(ScrollUpdateNotification notification) {
    if (!_scrollHandoffUsesBouncing ||
        !_isSameActiveScrollable(notification) ||
        notification.dragDetails == null) {
      return;
    }

    // 原始 Pointer 已接管后，反向位移也由 Pointer 处理。
    if (_scrollHandoffUsesPointer) return;

    final metrics = notification.metrics;

    if (metrics.pixels < metrics.minScrollExtent) {
      _bouncingOverscroll = metrics.minScrollExtent - metrics.pixels;

      _setScrollHandoffOffset(_bouncingOverscroll);
      return;
    }

    _scrollOverscroll = 0;
    _bouncingOverscroll = 0;

    _setScrollHandoffOffset(0);
  }

  void _finishScrollHandoff(ScrollEndNotification notification) {
    if (!_isSameActiveScrollable(notification)) return;

    // Pointer 模式由 PointerUp 统一结束。
    // 避免 ScrollEnd 和 PointerUp 分别触发两次吸附。
    if (_scrollHandoffUsesPointer && _dockPointer != null) {
      return;
    }

    final velocity = notification.dragDetails?.primaryVelocity ?? 0;

    final draggedDistance = _offset - _maxOffset;

    final shouldDismiss =
        widget.enableDismiss &&
        _dragStartedDocked &&
        (draggedDistance >= widget.dismissDistance ||
            (draggedDistance > 0 && velocity > widget.velocityThreshold));

    _clearScrollHandoff();

    if (shouldDismiss) {
      dismiss();
      return;
    }

    if (velocity > widget.velocityThreshold) {
      _snapTo(_maxOffset);
    } else if (velocity < -widget.velocityThreshold) {
      _snapTo(0);
    } else {
      _snapTo(_offset > _maxOffset / 2 ? _maxOffset : 0);
    }
  }

  void _clearScrollHandoff() {
    _scrollHandoffActive = false;
    _scrollHandoffUsesBouncing = false;
    _scrollHandoffUsesPointer = false;

    _activeScrollContext = null;

    _scrollOverscroll = 0;
    _bouncingOverscroll = 0;
    _scrollStartOffset = 0;
  }

  bool _onScrollNotification(ScrollNotification notification) {
    // dragAnywhere=false 的原有语义是只有手柄能拖动，
    // 因此不允许列表滚动接管 Dock。
    if (!widget.dragAnywhere ||
        !widget.dragAtScrollTop ||
        _isBusy ||
        !_initialized) {
      return false;
    }

    final metrics = notification.metrics;

    // 横向 PageView 的通知不会被接管，左右翻页保持原生行为。
    // 纵向 PageView 和纵向列表仅在顶部继续下拉时参与接管。
    if (!_isVerticalForwardScroll(metrics) ||
        !(_isRegisteredScrollable(notification))) {
      return false;
    }

    if (_scrollHandoffActive) {
      if (!_isSameActiveScrollable(notification)) {
        return false;
      }

      if (notification is OverscrollNotification) {
        _handleClampingOverscroll(notification);
      } else if (notification is ScrollUpdateNotification) {
        _handleScrollUpdate(notification);
      } else if (notification is ScrollEndNotification) {
        _finishScrollHandoff(notification);
      }

      return false;
    }

    // ClampingScrollPhysics：只接管列表顶部继续下拉产生的剩余距离。
    if (notification is OverscrollNotification) {
      final pullingPastTop =
          notification.overscroll < 0 && _isAtScrollTop(metrics);

      if (notification.dragDetails == null || !pullingPastTop) {
        return false;
      }

      _beginScrollHandoff(notification);
      _handleClampingOverscroll(notification);
      return false;
    }

    // BouncingScrollPhysics：只接管 pixels 越过 minScrollExtent 的顶部下拉。
    // 到达 maxScrollExtent 后继续上拉不会启动 Dock 接管。
    if (notification is ScrollUpdateNotification) {
      final pastTop = metrics.pixels < metrics.minScrollExtent;

      if (notification.dragDetails == null || !pastTop) {
        return false;
      }

      _beginScrollHandoff(notification, usesBouncing: true);
      _handleScrollUpdate(notification);
    }

    return false;
  }

  // ============================================================
  // Gesture
  // ============================================================

  void _onDragStart(DragStartDetails details) {
    if (_isBusy || !_initialized) return;

    ++_snapRequestId;

    _motionController.stop();
    _clearScrollHandoff();

    _dragStartedDocked = (_offset - _maxOffset).abs() < 1.0;

    _setStatus(DraggableDockStatus.dragging);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isBusy || !_initialized) return;

    final delta = details.delta.dy;

    double maxDragOffset = _maxOffset;

    // 只有从已经停靠的状态开始下拉，
    // 才允许超过停靠位置，形成关闭拖动。
    if (widget.enableDismiss && _dragStartedDocked) {
      maxDragOffset += _containerHeight * 0.6;
    }

    setState(() {
      _offset = (_offset + delta).clamp(0.0, maxDragOffset).toDouble();
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_isBusy || !_initialized) return;

    final velocity = details.primaryVelocity ?? 0;

    // 只有从停靠状态开始继续向下拖动，
    // 才允许关闭 A。
    if (widget.enableDismiss && _dragStartedDocked) {
      final draggedDistance = _offset - _maxOffset;

      final shouldDismiss =
          draggedDistance >= widget.dismissDistance ||
          (draggedDistance > 0 && velocity > widget.velocityThreshold);

      if (shouldDismiss) {
        dismiss();
        return;
      }
    }

    // 快速下滑：停靠。
    if (velocity > widget.velocityThreshold) {
      _snapTo(_maxOffset);
      return;
    }

    // 快速上滑：展开。
    if (velocity < -widget.velocityThreshold) {
      _snapTo(0);
      return;
    }

    // 慢速滑动：根据当前位置决定。
    _snapTo(_offset > _maxOffset / 2 ? _maxOffset : 0);
  }

  // ============================================================
  // External controller methods
  // ============================================================

  /// 展开 A。
  void expand() {
    _snapTo(0);
  }

  /// 停靠 A。
  void dock() {
    _snapTo(_maxOffset);
  }

  /// 切换状态。
  void toggle() {
    if (_isBusy) return;

    _snapTo(_offset > _maxOffset / 2 ? 0 : _maxOffset);
  }

  /// 关闭 A。
  void dismiss() {
    ++_snapRequestId;
    if (_dismissed || _status == DraggableDockStatus.dismissing) {
      return;
    }

    _motionController.stop();
    _clearScrollHandoff();

    _setStatus(DraggableDockStatus.dismissing);

    _dismissController.forward(from: 0);
  }

  /// 恢复 A 页面。
  void reset() {
    ++_snapRequestId;
    _motionController.stop();
    _dismissController.stop();

    _dismissController.value = 0;

    _dismissed = false;

    _offset = 0;

    _motionStart = 0;
    _motionEnd = 0;

    _dragStartedDocked = false;
    _clearScrollHandoff();

    _setStatus(DraggableDockStatus.expanded);

    if (mounted) setState(() {});
  }

  // ============================================================
  // Dismiss animation
  // ============================================================

  void _handleDismissTick() {
    if (!mounted) return;

    setState(() {});
  }

  void _handleDismissStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;

    setState(() {
      _dismissed = true;
      _offset = _containerHeight;
    });

    _setStatus(DraggableDockStatus.dismissed);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      widget.onDismissed?.call();
    });
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motionController,
      builder: (context, child) {
        if (_motionController.isAnimating) {
          _offset =
              _motionStart +
              (_motionEnd - _motionStart) * _motionController.value;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.hasBoundedHeight
                ? constraints.maxHeight
                : MediaQuery.sizeOf(context).height;

            final width = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;

            if (!_initialized || (_containerHeight - height).abs() > 0.01) {
              _containerHeight = height;
              _scheduleLayoutUpdate();
            }

            final maxOffset = _calculateMaxOffset(height);

            // 正常吸附范围仍然是 0..maxOffset。
            // 只有从已停靠状态开始的关闭手势，才允许显示超出停靠位置的拖动距离。
            final maxDisplayOffset = widget.enableDismiss && _dragStartedDocked
                ? maxOffset + height * 0.6
                : maxOffset;

            final currentOffset = _initialized
                ? _offset.clamp(0.0, maxDisplayOffset).toDouble()
                : (widget.initialDocked ? maxOffset : 0.0);

            if (_dismissed) {
              return SizedBox.expand(child: widget.pageB);
            }

            final progress = maxOffset <= 0
                ? 0.0
                : (currentOffset / maxOffset).clamp(0.0, 1.0);

            final radius = widget.topRadius * progress;

            // B 页面在 A 完全展开时为 widget.bScale，
            // A 完全停靠时为 1.0。
            final bScale = widget.bScale + (1.0 - widget.bScale) * progress;

            final dismissProgress = _dismissController.value;

            final displayOffset = currentOffset + (height * dismissProgress);

            final opacity = 1.0 - dismissProgress;

            final aPage = SizedBox(
              width: width,
              height: height,
              child: widget.pageA,
            );

            return ColoredBox(
              color: widget.backgroundColor,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // =================================================
                  // B 页面
                  // =================================================

                  Positioned.fill(
                    child: Transform.scale(scale: bScale, child: widget.pageB),
                  ),

                  // =================================================
                  // A 页面
                  // =================================================
                  Positioned(
                    top: displayOffset,
                    left: 0,
                    right: 0,
                    height: height,
                    child: Opacity(
                      opacity: opacity,
                      child: _buildDraggablePage(aPage, progress, radius),
                    ),
                  ),

                  // =================================================
                  // C 页面
                  // =================================================
                  widget.pageC ?? const SizedBox.shrink(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // Draggable page
  // ============================================================

  Widget _buildDraggablePage(Widget child, double progress, double radius) {
    final scrollAwareChild = NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: child,
    );

    if (!widget.dragAnywhere) {
      return Stack(
        children: [
          Positioned.fill(child: scrollAwareChild),
          Positioned(top: 0, left: 0, right: 0, child: _buildHandle()),
        ],
      );
    }

    final isDocked = _isDockedForGesture;

    final content = Stack(
      children: [
        Positioned.fill(child: scrollAwareChild),
        if (widget.dragHandleBuilder != null || widget.enableHandleTap)
          Positioned(top: 0, left: 0, right: 0, child: _buildHandle()),
      ],
    );

    // 重要：无论展开还是停靠，始终保持相同的组件层级：
    // RawGestureDetector -> Listener -> GestureDetector -> content。
    // 不能在 GestureDetector / RawGestureDetector 之间切换根组件，
    // 否则 Flutter 可能卸载并重建 pageA 子树，导致 DefaultTabController
    // 回到初始 Tab（例如 Tab2 在停靠后变成 Tab1）。
    //
    // 停靠状态由方向锁定识别器处理原始 Pointer 序列；展开状态则由
    // GestureDetector 处理普通 Dock 拖动，Scrollable 顶部越界仍由
    // ScrollNotification 接管。Listener 在两种状态下保持稳定，仅在
    // 停靠状态记录原始 PointerEvent。
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: isDocked || _dockPointerDragActive
          ? <Type, GestureRecognizerFactory>{
              _DockAxisLockGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    _DockAxisLockGestureRecognizer
                  >(
                    () => _DockAxisLockGestureRecognizer(debugOwner: this),
                    (instance) {},
                  ),
            }
          : <Type, GestureRecognizerFactory>{},
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _handleDockPointerDown,
        onPointerMove: _handleDockPointerMove,
        onPointerUp: _handleDockPointerUp,
        onPointerCancel: _handleDockPointerCancel,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragStart: isDocked ? null : _onDragStart,
          onVerticalDragUpdate: isDocked ? null : _onDragUpdate,
          onVerticalDragEnd: isDocked ? null : _onDragEnd,
          child: content,
        ),
      ),
    );
  }

  bool get _isDockedForGesture =>
      _initialized &&
      _maxOffset > 0 &&
      (_offset - _maxOffset).abs() < 1.0 &&
      !_isBusy;

  void _handleDockPointerDown(PointerDownEvent event) {
    if (_isBusy || !_initialized || _dockPointer != null) {
      return;
    }

    _dockPointer = event.pointer;
    _dockPointerDownPosition = event.position;
    _dockPointerLastPosition = event.position;

    _dockVelocityTracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);

    _dockPointerAxisResolved = false;
    _dockPointerIsVertical = false;
    _dockPointerDragActive = false;

    _scrollHandoffUsesPointer = false;
    _dockPointerSequenceEnded = false;

    // 完全停靠时，使用原始 Pointer 处理 Dock 手势。
    // 展开状态则先记录 Pointer，等待 ScrollNotification 判断是否接管。
    if (_isDockedForGesture) {
      _dockPointerAxisResolved = false;
    }
  }

  void _handleDockPointerMove(PointerMoveEvent event) {
    if (event.pointer != _dockPointer ||
        _dockPointerDownPosition == null ||
        _dockPointerSequenceEnded) {
      return;
    }

    _dockVelocityTracker?.addPosition(event.timeStamp, event.position);

    final down = _dockPointerDownPosition!;
    final last = _dockPointerLastPosition ?? down;

    final totalDelta = event.position - down;
    final incrementalDelta = event.position - last;

    _dockPointerLastPosition = event.position;

    // ============================================================
    // 情况一：ScrollNotification 已经把当前手势交给 Dock。
    //
    // 此时不再等待 GestureDetector 或 ScrollNotification 提供位移。
    // 同一次 Pointer 序列的上拉、下拉全部由原始 Pointer 处理。
    // ============================================================

    if (_scrollHandoffActive && _scrollHandoffUsesPointer) {
      if (!_dockPointerDragActive) {
        return;
      }

      if (incrementalDelta.dy.abs() < 0.001) return;

      _onDragUpdate(
        DragUpdateDetails(
          delta: Offset(0, incrementalDelta.dy),
          primaryDelta: incrementalDelta.dy,
          globalPosition: event.position,
        ),
      );

      return;
    }

    // ============================================================
    // 情况二：Dock 已经停靠。
    //
    // 方向锁定：
    // - 纵向：Dock 接管。
    // - 横向：交还给 PageView。
    // ============================================================

    if (_isDockedForGesture || _dockPointerDragActive) {
      if (!_dockPointerAxisResolved) {
        if (totalDelta.distance < kTouchSlop) return;

        _dockPointerAxisResolved = true;
        _dockPointerIsVertical = totalDelta.dy.abs() > totalDelta.dx.abs();

        if (!_dockPointerIsVertical) {
          return;
        }

        _dockPointerDragActive = true;

        _dockScrollHold?.cancel();
        _dockScrollHold = _holdScrollableAt(down);

        _onDragStart(DragStartDetails(globalPosition: down));

        // 补偿识别 touch slop 期间的位移。
        if (totalDelta.dy.abs() > 0.001) {
          _onDragUpdate(
            DragUpdateDetails(
              delta: Offset(0, totalDelta.dy),
              primaryDelta: totalDelta.dy,
              globalPosition: event.position,
            ),
          );
        }

        return;
      }

      if (!_dockPointerIsVertical || !_dockPointerDragActive) {
        return;
      }

      if (incrementalDelta.dy.abs() < 0.001) return;

      _onDragUpdate(
        DragUpdateDetails(
          delta: Offset(0, incrementalDelta.dy),
          primaryDelta: incrementalDelta.dy,
          globalPosition: event.position,
        ),
      );

      return;
    }

    // ============================================================
    // 情况三：展开状态。
    //
    // 不主动抢夺 Scrollable 的手势。
    // 列表正常滚动，到达顶部后由 ScrollNotification 启动接管。
    // ============================================================
  }

  ScrollHoldController? _holdScrollableAt(Offset globalPosition) {
    final controllers = widget.controller?._scrollControllers;
    if (controllers == null || controllers.isEmpty) return null;

    ScrollPosition? target;
    double targetArea = double.infinity;

    for (final controller in controllers) {
      if (!controller.hasClients) continue;
      for (final position in controller.positions) {
        final context = position.context.notificationContext;
        if (context == null) continue;
        final renderObject = context.findRenderObject();
        if (renderObject is! RenderBox || !renderObject.attached) continue;

        final local = renderObject.globalToLocal(globalPosition);
        if (!renderObject.size.contains(local)) continue;

        final area = renderObject.size.width * renderObject.size.height;
        if (area < targetArea) {
          target = position;
          targetArea = area;
        }
      }
    }

    return target?.hold(() {});
  }

  void _handleDockPointerUp(PointerUpEvent event) {
    if (event.pointer != _dockPointer || _dockPointerSequenceEnded) {
      return;
    }

    _dockVelocityTracker?.addPosition(event.timeStamp, event.position);

    _dockPointerSequenceEnded = true;

    final wasPointerHandoff = _scrollHandoffActive && _scrollHandoffUsesPointer;

    final wasDockDrag = _dockPointerDragActive;

    if (wasDockDrag) {
      final velocity =
          _dockVelocityTracker?.getVelocity().pixelsPerSecond.dy ?? 0;

      if (wasPointerHandoff) {
        _clearScrollHandoff();
      }

      _onDragEnd(
        DragEndDetails(
          primaryVelocity: velocity,
          velocity: Velocity(pixelsPerSecond: Offset(0, velocity)),
        ),
      );
    } else if (_scrollHandoffActive && !_scrollHandoffUsesPointer) {
      // 非 Pointer 接管模式继续使用原来的 ScrollNotification 结束机制。
      _dockPointerSequenceEnded = false;
    }

    _finishDockPointerSequence();
  }

  void _handleDockPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _dockPointer || _dockPointerSequenceEnded) {
      return;
    }

    _dockPointerSequenceEnded = true;

    if (_scrollHandoffActive && _scrollHandoffUsesPointer) {
      _clearScrollHandoff();
    }

    if (_dockPointerDragActive) {
      _onDragEnd(DragEndDetails(primaryVelocity: 0));
    }

    _finishDockPointerSequence();
  }

  void _finishDockPointerSequence() {
    _dockScrollHold?.cancel();
    _dockScrollHold = null;

    _dockPointer = null;
    _dockPointerDownPosition = null;
    _dockPointerLastPosition = null;
    _dockVelocityTracker = null;

    _dockPointerAxisResolved = false;
    _dockPointerIsVertical = false;
    _dockPointerDragActive = false;

    _scrollHandoffUsesPointer = false;
    _dockPointerSequenceEnded = false;
  }

  // ============================================================
  // Handle
  // ============================================================

  Widget _buildHandle() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enableHandleTap ? toggle : null,
      onVerticalDragStart: widget.dragAnywhere ? null : _onDragStart,
      onVerticalDragUpdate: widget.dragAnywhere ? null : _onDragUpdate,
      onVerticalDragEnd: widget.dragAnywhere ? null : _onDragEnd,
      child:
          widget.dragHandleBuilder?.call(context) ?? const _DefaultDockHandle(),
    );
  }
}

/// 在 Dock 停靠状态下进行方向锁定的手势识别器。
///
/// 与普通 VerticalDragGestureRecognizer 不同，这个识别器在纵向意图
/// 明确后立即接受手势，因此可以在同一手势序列中排斥内部 Scrollable
/// 和 TabBarView 的横向 PageView；横向意图则立即拒绝，不影响翻页。
class _DockAxisLockGestureRecognizer extends OneSequenceGestureRecognizer {
  _DockAxisLockGestureRecognizer({super.debugOwner});

  final Map<int, Offset> _initialPositions = <int, Offset>{};

  final Set<int> _resolvedPointers = <int>{};

  static const double _axisLockDistance = 6.0;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _initialPositions[event.pointer] = event.position;

    startTrackingPointer(event.pointer, event.transform);
  }

  @override
  void handleEvent(PointerEvent event) {
    final pointer = event.pointer;

    if (event is PointerMoveEvent && !_resolvedPointers.contains(pointer)) {
      final initial = _initialPositions[pointer];

      if (initial != null) {
        final delta = event.position - initial;

        if (delta.distance >= _axisLockDistance) {
          _resolvedPointers.add(pointer);

          final isVertical = delta.dy.abs() > delta.dx.abs();

          resolvePointer(
            pointer,
            isVertical
                ? GestureDisposition.accepted
                : GestureDisposition.rejected,
          );
        }
      }

      return;
    }

    if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_resolvedPointers.contains(pointer)) {
        resolvePointer(pointer, GestureDisposition.rejected);
      }

      _initialPositions.remove(pointer);
      _resolvedPointers.remove(pointer);

      stopTrackingPointer(pointer);
    }
  }

  @override
  void acceptGesture(int pointer) {}

  @override
  void rejectGesture(int pointer) {}

  @override
  void didStopTrackingLastPointer(int pointer) {
    _initialPositions.remove(pointer);
    _resolvedPointers.remove(pointer);
  }

  @override
  String get debugDescription => 'dockAxisLock';
}

/// 默认拖动指示条。
class _DefaultDockHandle extends StatelessWidget {
  const _DefaultDockHandle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
