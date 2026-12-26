import 'package:flutter/material.dart';

import '../../../../domain/models/leaderboard_entry.dart';
import '../../../../domain/models/player_stats.dart';
import '../../../core/theme/tetra_colors.dart';
import '../../../core/theme/tetra_theme.dart';
import '../../../core/theme/tetra_typography.dart';
import '../../../core/utils/score_formatter.dart';
import '../../../core/widgets/corner_notches.dart';
import '../../../core/widgets/tetra_buttons.dart';
import '../../../core/widgets/theme_toggle_pill.dart';

/// Game Over Screen rendering either:
/// - `REKOR BARU!` (`screens/game-over-screen/GameOverScreen.html`) when [result.isNewRecord] is true
/// - `BELUM REKOR` (`screens/game-over-no-record/GameOverNoRecord.html`) otherwise.
///
/// Both states include a confirmed Reset Leaderboard action to wipe local
/// records back to clean slate (0) while keeping username and theme intact.
class GameOverScreen extends StatefulWidget {
  const GameOverScreen({
    super.key,
    required this.result,
    required this.themeController,
    required this.onRetry,
    required this.onReturnHome,
    this.onResetLeaderboard,
  });

  final GameResultSummary result;
  final ThemeController themeController;
  final VoidCallback onRetry;
  final VoidCallback onReturnHome;
  final Future<void> Function()? onResetLeaderboard;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  late List<LeaderboardEntry> _leaderboard;
  late int _highScore;
  late int _pointsShortOfRecord;
  late int? _newEntryIndex;
  bool _isResetting = false;

  @override
  void initState() {
    super.initState();
    _leaderboard = List<LeaderboardEntry>.from(widget.result.leaderboard);
    _highScore = widget.result.highScore;
    _pointsShortOfRecord = widget.result.pointsShortOfRecord;
    _newEntryIndex = widget.result.newEntryIndex;
  }

  bool get _canReset =>
      !_isResetting && (_leaderboard.isNotEmpty || _highScore > 0);

  Future<void> _confirmResetLeaderboard() async {
    if (!_canReset) return;
    final colors = TetraColors.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          key: const Key('reset_leaderboard_dialog'),
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(color: colors.outlineVariant, width: 1),
          ),
          title: Text(
            'RESET PAPAN PERINGKAT?',
            style: TetraTypography.labelLg(colors.onSurface),
          ),
          content: Text(
            'Semua skor tertinggi, level terbaik, dan 3 peringkat teratas lokal akan dihapus dan kembali ke 0.',
            style: TetraTypography.bodyMd(colors.onSurfaceVariant),
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('cancel_reset_leaderboard_btn'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'BATAL',
                style: TetraTypography.labelMd(colors.onSurfaceVariant),
              ),
            ),
            TextButton(
              key: const Key('confirm_reset_leaderboard_btn'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'RESET',
                style: TetraTypography.labelMd(colors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isResetting = true);
    try {
      await widget.onResetLeaderboard?.call();
      if (!mounted) return;
      setState(() {
        _leaderboard = const <LeaderboardEntry>[];
        _highScore = 0;
        _pointsShortOfRecord = 0;
        _newEntryIndex = null;
        _isResetting = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: colors.onSurface,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            content: Text(
              'Papan peringkat lokal berhasil direset.',
              style: TetraTypography.bodyMd(colors.surface),
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isResetting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);

    return TetraShell(
      child: Column(
        children: <Widget>[
          _buildHeader(colors),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildBannerSection(colors),
                  _buildScoreHeroSection(colors),
                  _buildStatsBreakdown(colors),
                  _buildLeaderboardSection(colors),
                ],
              ),
            ),
          ),
          _buildBottomActions(colors),
        ],
      ),
    );
  }

  Widget _buildHeader(TetraColors colors) {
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
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: colors.outlineVariant, width: 1),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      color: colors.tetroZ,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'TETRA // SELESAI',
                        style: TetraTypography.labelMd(colors.onSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ThemeTogglePill(
                    themeController: widget.themeController,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerSection(TetraColors colors) {
    final isNewRecord = widget.result.isNewRecord;
    final levelStr = ScoreFormatter.formatTwoDigits(widget.result.level);

    return CornerNotches(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.outlineVariant, width: 1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 4),
            Container(
              key: const Key('gameover_record_badge'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isNewRecord ? colors.accent : colors.surfaceContainer,
                borderRadius: BorderRadius.circular(2),
                border: isNewRecord
                    ? null
                    : Border.all(color: colors.outlineVariant, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    isNewRecord
                        ? Icons.emoji_events_outlined
                        : Icons.trending_up_rounded,
                    size: 16,
                    color: isNewRecord
                        ? colors.onAccent
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isNewRecord ? 'REKOR BARU!' : 'BELUM REKOR',
                    style: TetraTypography.labelSm(
                      isNewRecord ? colors.onAccent : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'PERMAINAN BERAKHIR',
              style: TetraTypography.headlineLgMobile(colors.onSurface),
            ),
            const SizedBox(height: 10),
            Text(
              isNewRecord
                  ? 'Bagus sekali! Kamu berhasil melampaui rekor sebelumnya dan mencapai Level $levelStr.'
                  : 'Nice Try! Coba lagi dan lampaui rekor sebelumnya.',
              style: TetraTypography.bodyMd(colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreHeroSection(TetraColors colors) {
    final isNewRecord = widget.result.isNewRecord;
    final scoreFormatted = ScoreFormatter.formatScore(
      widget.result.score,
      minDigits: 5,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (isNewRecord)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'SKOR AKHIR',
                  style: TetraTypography.labelSm(colors.onSurfaceVariant),
                ),
                Text(
                  'PEMAIN: ${widget.result.username}',
                  key: const Key('gameover_player_name'),
                  style: TetraTypography.labelSm(colors.primary),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: RichText(
                    key: const Key('gameover_player_name'),
                    text: TextSpan(
                      style: TetraTypography.labelSm(colors.onSurfaceVariant),
                      children: <InlineSpan>[
                        const TextSpan(text: 'SKOR AKHIR • '),
                        TextSpan(
                          text: widget.result.username,
                          style: TetraTypography.labelSm(colors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'KURANG ${ScoreFormatter.formatScore(_pointsShortOfRecord)} POIN',
                  key: const Key('gameover_points_short'),
                  style: TetraTypography.labelSm(colors.onSurfaceVariant),
                ),
              ],
            ),
          const SizedBox(height: 6),
          Text(
            scoreFormatted,
            key: const Key('gameover_final_score'),
            style: TetraTypography.scoreHero(
              isNewRecord ? colors.primary : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBreakdown(TetraColors colors) {
    final isNewRecord = widget.result.isNewRecord;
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
              child: _StatBreakdownCell(
                label: 'REKOR',
                value: ScoreFormatter.formatScore(_highScore),
                valueKey: const Key('gameover_high_score_stat'),
                valueColor: isNewRecord ? colors.onSurface : colors.primary,
                showRightBorder: true,
              ),
            ),
            Expanded(
              child: _StatBreakdownCell(
                label: 'LEVEL',
                value: ScoreFormatter.formatTwoDigits(widget.result.level),
                valueColor: colors.onSurface,
                showRightBorder: true,
              ),
            ),
            Expanded(
              child: _StatBreakdownCell(
                label: 'BARIS',
                value: ScoreFormatter.formatTwoDigits(widget.result.lines),
                valueColor: colors.onSurface,
                showRightBorder: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardSection(TetraColors colors) {
    final canReset = _canReset;
    final resetTint = canReset
        ? colors.error
        : colors.onSurfaceVariant.withValues(alpha: 0.45);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  '3 PERINGKAT TERATAS',
                  style: TetraTypography.labelSm(colors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'LOKAL',
                style: TetraTypography.labelSm(colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              border: Border.all(color: colors.outlineVariant, width: 1),
            ),
            child: _leaderboard.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    child: Text(
                      'Belum ada rekor tercatat. Main dan cetak skor pertamamu!',
                      key: const Key('empty_leaderboard_message'),
                      style: TetraTypography.bodyMd(colors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    children: List<Widget>.generate(_leaderboard.length, (i) {
                      final entry = _leaderboard[i];
                      final isFirst = i == 0;
                      final isNewHere = _newEntryIndex == i;
                      final displayName = isNewHere
                          ? '${entry.username} (Baru)'
                          : entry.username;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isFirst
                              ? colors.surface
                              : colors.surfaceContainerLow,
                          border: i > 0
                              ? Border(
                                  top: BorderSide(
                                    color: colors.outlineVariant,
                                    width: 1,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isFirst
                                          ? colors.accent
                                          : colors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(2),
                                      border: isFirst
                                          ? null
                                          : Border.all(
                                              color: colors.outlineVariant,
                                              width: 1,
                                            ),
                                    ),
                                    child: Text(
                                      '#${i + 1}',
                                      style: TetraTypography.labelSm(
                                        isFirst
                                            ? colors.onAccent
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      displayName,
                                      overflow: TextOverflow.ellipsis,
                                      style: isFirst || isNewHere
                                          ? TetraTypography.titleMd(
                                              colors.onSurface,
                                            )
                                          : TetraTypography.bodyMd(
                                              colors.onSurface,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              ScoreFormatter.formatScore(entry.score),
                              style: isFirst || isNewHere
                                  ? TetraTypography.scoreMd(colors.primary)
                                  : TetraTypography.scoreSm(colors.onSurface),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
          ),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            enabled: canReset,
            label: 'Reset papan peringkat lokal',
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: colors.outlineVariant, width: 1),
              ),
              child: InkWell(
                key: const Key('reset_leaderboard_btn'),
                onTap: canReset ? _confirmResetLeaderboard : null,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: resetTint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'RESET PAPAN PERINGKAT',
                          style: TetraTypography.labelSm(resetTint),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(TetraColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TetraPrimaryButton(
            key: const Key('retry_btn'),
            label: 'Coba Lagi',
            icon: Icons.replay_rounded,
            onPressed: widget.onRetry,
          ),
          const SizedBox(height: 12),
          TetraSecondaryButton(
            key: const Key('return_home_btn'),
            label: 'Kembali ke Beranda',
            onPressed: widget.onReturnHome,
          ),
        ],
      ),
    );
  }
}

class _StatBreakdownCell extends StatelessWidget {
  const _StatBreakdownCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.showRightBorder,
    this.valueKey,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool showRightBorder;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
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
          const SizedBox(height: 4),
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
