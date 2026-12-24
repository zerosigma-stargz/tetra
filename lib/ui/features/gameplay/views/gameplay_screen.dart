import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/game_repository.dart';
import '../../../../domain/models/player_stats.dart';
import '../../../core/theme/tetra_colors.dart';
import '../../../core/theme/tetra_theme.dart';
import '../../../core/theme/tetra_typography.dart';
import '../../../core/utils/score_formatter.dart';
import '../../../core/widgets/tetra_buttons.dart';
import '../../../core/widgets/theme_toggle_pill.dart';
import '../view_models/gameplay_view_model.dart';
import 'widgets/next_piece_preview.dart';
import 'widgets/playfield_painter.dart';

/// Gameplay Screen (Permainan) faithful to `screens/gameplay-screen/GameplayScreen.html`.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.repository,
    required this.themeController,
    required this.username,
    required this.onGameOver,
    this.viewModelOverride,
  });

  final GameRepository repository;
  final ThemeController themeController;
  final String username;
  final void Function(GameResultSummary summary) onGameOver;
  final GameplayViewModel? viewModelOverride;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final GameplayViewModel _viewModel;
  late final bool _ownsViewModel;
  late final Ticker _ticker;
  final FocusNode _keyboardFocusNode = FocusNode();

  Duration _lastElapsed = Duration.zero;

  // Touch drag tracking
  double _dragAccumX = 0;
  double _dragAccumY = 0;
  double _totalDragDistance = 0;
  bool _didHorizontalDrag = false;
  bool _didVerticalDrag = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (widget.viewModelOverride != null) {
      _viewModel = widget.viewModelOverride!;
      _ownsViewModel = false;
    } else {
      _viewModel = GameplayViewModel(
        repository: widget.repository,
        username: widget.username,
        onGameCompleted: _handleGameCompleted,
      );
      _ownsViewModel = true;
      _viewModel.startNewGame();
    }

    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _keyboardFocusNode.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _viewModel.pauseIfRunning();
    }
  }

  void _onTick(Duration elapsed) {
    final delta = _lastElapsed == Duration.zero
        ? const Duration(milliseconds: 16)
        : elapsed - _lastElapsed;
    _lastElapsed = elapsed;
    _viewModel.onTick(delta);
  }

  void _handleGameCompleted(GameResultSummary summary) {
    if (!mounted) return;
    widget.onGameOver(summary);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _viewModel.moveLeft();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _viewModel.moveRight();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      _viewModel.rotate();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      _viewModel.softDropStep();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && event is KeyDownEvent) {
      _viewModel.hardDrop();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyP && event is KeyDownEvent) {
      _viewModel.togglePause();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onBoardPanStart(DragStartDetails details) {
    _dragAccumX = 0;
    _dragAccumY = 0;
    _totalDragDistance = 0;
    _didHorizontalDrag = false;
    _didVerticalDrag = false;
  }

  void _onBoardPanUpdate(DragUpdateDetails details, double cellSize) {
    if (_viewModel.state.isPaused || _viewModel.state.isGameOver) return;
    final stepX = (cellSize * 0.92).clamp(18.0, 40.0);
    final stepY = (cellSize * 0.85).clamp(16.0, 36.0);

    _dragAccumX += details.delta.dx;
    _dragAccumY += details.delta.dy;
    _totalDragDistance += details.delta.distance;

    while (_dragAccumX >= stepX) {
      _dragAccumX -= stepX;
      _didHorizontalDrag = true;
      _viewModel.moveRight();
    }
    while (_dragAccumX <= -stepX) {
      _dragAccumX += stepX;
      _didHorizontalDrag = true;
      _viewModel.moveLeft();
    }
    while (_dragAccumY >= stepY) {
      _dragAccumY -= stepY;
      _didVerticalDrag = true;
      _viewModel.softDropStep();
    }
  }

  void _onBoardPanEnd(DragEndDetails details) {
    if (_viewModel.state.isPaused || _viewModel.state.isGameOver) return;
    final velocity = details.velocity.pixelsPerSecond;
    // Fast downward flick triggers instant hard drop!
    if (velocity.dy > 850 &&
        velocity.dy.abs() > velocity.dx.abs() * 1.4 &&
        !_didHorizontalDrag) {
      _viewModel.hardDrop();
    } else if (!_didHorizontalDrag &&
        !_didVerticalDrag &&
        _totalDragDistance < 10) {
      _viewModel.rotate();
    }
  }

  Future<void> _confirmExitToHome() async {
    final score = _viewModel.state.score;
    if (score <= 0 || _viewModel.state.isGameOver) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    _viewModel.pauseIfRunning();
    final colors = TetraColors.of(context);
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(color: colors.outlineVariant, width: 1),
          ),
          title: Text(
            'KELUAR PERMAINAN?',
            style: TetraTypography.labelLg(colors.onSurface),
          ),
          content: Text(
            'Permainan yang sedang berlangsung belum disimpan ke papan peringkat.',
            style: TetraTypography.bodyMd(colors.onSurfaceVariant),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'LANJUT MAIN',
                style: TetraTypography.labelMd(colors.primary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'KE BERANDA',
                style: TetraTypography.labelMd(colors.error),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (shouldExit == true) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmExitToHome();
        }
      },
      child: Focus(
        focusNode: _keyboardFocusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: TetraShell(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final gameState = _viewModel.state;
              return Column(
                children: <Widget>[
                  _buildTopHeader(colors, gameState.difficulty.tierLabel),
                  _buildTelemetryStrip(colors),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(child: _buildPlayfieldContainer(colors)),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 96,
                            child: _buildRightRail(colors),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildGestureFooter(colors),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(TetraColors colors, String tierLabel) {
    final isPaused = _viewModel.state.isPaused;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              TetraIconButton(
                key: const Key('home_btn'),
                icon: Icons.home_outlined,
                tooltip: 'Kembali ke beranda',
                onPressed: _confirmExitToHome,
              ),
              const SizedBox(width: 8),
              TetraIconButton(
                key: const Key('pause_btn'),
                icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                tooltip: isPaused ? 'Lanjutkan permainan' : 'Jeda permainan',
                onPressed: _viewModel.togglePause,
              ),
            ],
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                tierLabel,
                key: const Key('hud_tier_label'),
                style: TetraTypography.labelMd(colors.onSurface),
              ),
            ),
          ),
          ThemeTogglePill(themeController: widget.themeController),
        ],
      ),
    );
  }

  Widget _buildTelemetryStrip(TetraColors colors) {
    final state = _viewModel.state;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            Expanded(
              child: _TelemetryCell(
                label: 'SKOR',
                value: ScoreFormatter.formatScore(state.score, minDigits: 5),
                valueKey: const Key('hud_score'),
                valueColor: colors.onSurface,
                showRightBorder: true,
              ),
            ),
            Expanded(
              child: _TelemetryCell(
                label: 'LEVEL',
                value: ScoreFormatter.formatTwoDigits(state.level),
                valueKey: const Key('hud_level'),
                valueColor: colors.primary,
                showRightBorder: true,
              ),
            ),
            Expanded(
              child: _TelemetryCell(
                label: 'BARIS',
                value: ScoreFormatter.formatTwoDigits(state.lines),
                valueKey: const Key('hud_lines'),
                valueColor: colors.onSurface,
                showRightBorder: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayfieldContainer(TetraColors colors) {
    final state = _viewModel.state;
    return Container(
      key: const Key('playfield_board'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Maintain crisp square 10x20 cells inside available viewport.
          final maxCellW = constraints.maxWidth / 10;
          final maxCellH = constraints.maxHeight / 20;
          final cellSize = maxCellW < maxCellH ? maxCellW : maxCellH;
          final boardW = cellSize * 10;
          final boardH = cellSize * 20;

          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _viewModel.rotate,
                onPanStart: _onBoardPanStart,
                onPanUpdate: (d) => _onBoardPanUpdate(d, cellSize),
                onPanEnd: _onBoardPanEnd,
                child: SizedBox.expand(
                  child: Center(
                    child: SizedBox(
                      width: boardW,
                      height: boardH,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: PlayfieldPainter(
                            state: state,
                            colors: colors,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (state.levelBanner != null && !state.isPaused)
                Positioned(
                  top: 10,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        state.levelBanner!,
                        style: TetraTypography.labelSm(colors.onAccent),
                      ),
                    ),
                  ),
                ),
              if (state.isPaused) _buildPauseOverlay(colors),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPauseOverlay(TetraColors colors) {
    return Positioned.fill(
      child: Container(
        key: const Key('pause_overlay'),
        color: colors.surface.withValues(alpha: 0.94),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'JEDA',
              style: TetraTypography.headlineLgMobile(colors.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              _viewModel.state.difficulty.tierHint,
              textAlign: TextAlign.center,
              style: TetraTypography.bodyMd(colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TetraPrimaryButton(
              key: const Key('resume_btn'),
              label: 'Lanjutkan',
              onPressed: _viewModel.resume,
            ),
            const SizedBox(height: 10),
            TetraSecondaryButton(
              key: const Key('restart_from_pause_btn'),
              label: 'Ulangi',
              onPressed: _viewModel.startNewGame,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightRail(TetraColors colors) {
    final state = _viewModel.state;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            NextPiecePreview(nextPiece: state.nextPiece),
            const SizedBox(height: 10),
            _RightRailCard(
              label: 'PEMAIN',
              value: _viewModel.username,
              valueKey: const Key('gameplay_player_username'),
              isMonospace: false,
            ),
            const SizedBox(height: 10),
            _RightRailCard(
              label: 'REKOR',
              value: ScoreFormatter.formatScore(_viewModel.liveHighScore),
              valueKey: const Key('gameplay_high_score'),
              isMonospace: true,
            ),
          ],
        ),
        Material(
          color: colors.surfaceContainer,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: colors.outlineVariant, width: 1),
          ),
          child: InkWell(
            key: const Key('finish_game_btn'),
            onTap: _viewModel.finishGameNow,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.flag_outlined,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'SELESAI',
                      style: TetraTypography.labelSm(colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGestureFooter(TetraColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: _FooterHint(
              icon: Icons.touch_app_outlined,
              text: 'KETUK: PUTAR',
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            child: _FooterHint(
              icon: Icons.swipe_outlined,
              text: 'GESER: PINDAH',
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            child: _FooterHint(
              icon: Icons.arrow_downward_rounded,
              text: 'BAWAH',
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryCell extends StatelessWidget {
  const _TelemetryCell({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.valueColor,
    required this.showRightBorder,
  });

  final String label;
  final String value;
  final Key valueKey;
  final Color valueColor;
  final bool showRightBorder;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: showRightBorder
            ? Border(right: BorderSide(color: colors.outlineVariant, width: 1))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TetraTypography.labelSm(colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: valueKey,
              style: TetraTypography.scoreLg(valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _RightRailCard extends StatelessWidget {
  const _RightRailCard({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.isMonospace,
  });

  final String label;
  final String value;
  final Key valueKey;
  final bool isMonospace;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TetraTypography.labelSm(colors.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isMonospace
                ? TetraTypography.scoreMd(colors.onSurface)
                : TetraTypography.titleMd(colors.onSurface),
          ),
        ],
      ),
    );
  }
}

class _FooterHint extends StatelessWidget {
  const _FooterHint({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TetraTypography.labelSm(colors.onSurface)
                .copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
