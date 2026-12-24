import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/game_repository.dart';
import '../../../core/theme/tetra_colors.dart';
import '../../../core/theme/tetra_theme.dart';
import '../../../core/theme/tetra_typography.dart';
import '../../../core/utils/score_formatter.dart';
import '../../../core/widgets/corner_notches.dart';
import '../../../core/widgets/tetra_buttons.dart';
import '../../../core/widgets/theme_toggle_pill.dart';
import '../view_models/title_view_model.dart';
import 'widgets/preview_matrix_card.dart';

/// Title Screen (Beranda) faithful to `screens/title-screen/TitleScreen.html`.
class TitleScreen extends StatefulWidget {
  const TitleScreen({
    super.key,
    required this.viewModel,
    required this.themeController,
    required this.onStartGame,
  });

  final TitleViewModel viewModel;
  final ThemeController themeController;
  final Future<void> Function(String username) onStartGame;

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> {
  late final TextEditingController _usernameController;
  late final FocusNode _usernameFocusNode;

  @override
  void initState() {
    super.initState();
    _usernameController =
        TextEditingController(text: widget.viewModel.username);
    _usernameFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _usernameFocusNode.dispose();
    super.dispose();
  }

  void _focusAndSelectUsername() {
    _usernameFocusNode.requestFocus();
    _usernameController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _usernameController.text.length,
    );
  }

  Future<void> _handleStartPressed() async {
    _usernameFocusNode.unfocus();
    final activeUsername =
        await widget.viewModel.commitUsername(_usernameController.text);
    if (_usernameController.text != activeUsername) {
      _usernameController.text = activeUsername;
    }
    await widget.onStartGame(activeUsername);
    if (mounted) {
      widget.viewModel.refreshStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);

    return TetraShell(
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Column(
            children: <Widget>[
              _buildHeader(colors),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeroSection(colors),
                      _buildTelemetryRow(colors),
                      _buildUsernameSection(colors),
                      _buildGestureGuideSection(colors),
                    ],
                  ),
                ),
              ),
              _buildBottomActionStack(colors),
            ],
          );
        },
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
                      color: colors.tetroJ,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'TETRA // 01',
                          style: TetraTypography.labelMd(colors.onSurface),
                        ),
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
                  child:
                      ThemeTogglePill(themeController: widget.themeController),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(TetraColors colors) {
    return CornerNotches(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.outlineVariant, width: 1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text(
                    'TETRA KLASIK',
                    style: TetraTypography.displayLgMobile(colors.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    border: Border.all(color: colors.outlineVariant, width: 1),
                  ),
                  child: Text(
                    'GESTUR',
                    style: TetraTypography.labelSm(colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'permainan tetris mengembangkan daya kreatifitas dalam ruang terbatas',
              style: TetraTypography.bodyMd(colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            const PreviewMatrixCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryRow(TetraColors colors) {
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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: colors.outlineVariant, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'SKOR TERTINGGI',
                            style: TetraTypography.labelSm(
                              colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'TOP',
                            style: TetraTypography.labelSm(colors.onAccent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ScoreFormatter.formatScore(widget.viewModel.highScore),
                      key: const Key('title_high_score'),
                      style: TetraTypography.scoreXlMobile(colors.onSurface),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'LEVEL TERBAIK',
                      style: TetraTypography.labelSm(colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ScoreFormatter.formatTwoDigits(
                        widget.viewModel.bestLevel,
                      ),
                      key: const Key('title_best_level'),
                      style: TetraTypography.scoreXlMobile(colors.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsernameSection(TetraColors colors) {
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
                  'NAMA PEMAIN',
                  style: TetraTypography.labelSm(colors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'KETUK UNTUK UBAH',
                  style: TetraTypography.labelSm(colors.primary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: _usernameFocusNode,
            builder: (context, _) {
              final hasFocus = _usernameFocusNode.hasFocus;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(
                    color: hasFocus ? colors.primary : colors.outlineVariant,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.person_outline,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('username_input'),
                        controller: _usernameController,
                        focusNode: _usernameFocusNode,
                        maxLength: GameRepository.maxUsernameLength,
                        textInputAction: TextInputAction.done,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            GameRepository.maxUsernameLength,
                          ),
                        ],
                        style: TetraTypography.bodyMd(colors.onSurface),
                        decoration: InputDecoration(
                          isDense: true,
                          counterText: '',
                          border: InputBorder.none,
                          hintText: 'Masukkan username...',
                          hintStyle: TetraTypography.bodyMd(
                            colors.onSurfaceVariant,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                        onChanged: widget.viewModel.onUsernameChanged,
                        onSubmitted: (_) => _usernameFocusNode.unfocus(),
                      ),
                    ),
                    IconButton(
                      key: const Key('edit_username_btn'),
                      onPressed: _focusAndSelectUsername,
                      tooltip: 'Ubah nama pemain',
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGestureGuideSection(TetraColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'KONTROL GESTUR LAYAR',
            style: TetraTypography.labelSm(colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          const Row(
            children: <Widget>[
              Expanded(
                child: _GestureGuideTile(
                  icon: Icons.touch_app_outlined,
                  title: 'KETUK',
                  subtitle: 'Putar',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _GestureGuideTile(
                  icon: Icons.swipe_outlined,
                  title: 'GESER',
                  subtitle: 'Pindah',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _GestureGuideTile(
                  icon: Icons.arrow_downward_rounded,
                  title: 'BAWAH',
                  subtitle: 'Jatuh',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionStack(TetraColors colors) {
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
            key: const Key('start_game_btn'),
            label: 'Mulai Bermain',
            icon: Icons.play_arrow_rounded,
            onPressed: _handleStartPressed,
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: widget.themeController,
            builder: (context, _) {
              final isDark = widget.themeController.isDarkMode;
              return InkWell(
                key: const Key('theme_switch_footer'),
                onTap: widget.themeController.toggle,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(color: colors.outlineVariant, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Mode Gelap',
                        style: TetraTypography.bodyMd(colors.onSurface),
                      ),
                      Semantics(
                        toggled: isDark,
                        label: 'Aktifkan Mode Gelap',
                        child: AnimatedContainer(
                          duration: TetraTheme.themeSwitchDuration,
                          curve: TetraTheme.themeSwitchCurve,
                          width: 44,
                          height: 24,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colors.primary
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: AnimatedAlign(
                            duration: TetraTheme.themeSwitchDuration,
                            curve: TetraTheme.themeSwitchCurve,
                            alignment: isDark
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colors.onPrimary
                                    : colors.surfaceContainerLowest,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GestureGuideTile extends StatelessWidget {
  const _GestureGuideTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 6),
          Text(title, style: TetraTypography.labelSm(colors.onSurface)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TetraTypography.bodyMd(colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
