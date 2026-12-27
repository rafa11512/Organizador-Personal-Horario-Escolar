import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/screens/about_screen.dart';
import 'package:horario_escolar/presentation/screens/manage_subjects_screen.dart';
import 'package:horario_escolar/presentation/screens/professors_screen.dart';
import 'package:horario_escolar/presentation/screens/schedule_screen.dart';
import 'package:horario_escolar/presentation/screens/settings_screen.dart';
import 'package:horario_escolar/presentation/widgets/backup_actions.dart';
import 'package:horario_escolar/presentation/widgets/materias_grupos_panel.dart';
import 'package:horario_escolar/presentation/widgets/resumen_carga_card.dart';

/// Contenedor principal responsivo que adapta la navegacion a PC, tablet y movil.
class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.snapshot,
    required this.metrics,
  });

  final ScheduleSnapshot snapshot;
  final ScheduleMetrics metrics;

  static const List<({AppSection section, String label, IconData icon})>
      _navItems = [
    (
      section: AppSection.schedule,
      label: 'Horario Semanal',
      icon: Icons.calendar_month_outlined,
    ),
    (
      section: AppSection.professors,
      label: 'Ranking Profesores',
      icon: Icons.star_outline_rounded,
    ),
    (
      section: AppSection.manage,
      label: 'Gestor de Materias',
      icon: Icons.library_books_outlined,
    ),
    (
      section: AppSection.settings,
      label: 'Configuracion',
      icon: Icons.tune_rounded,
    ),
    (
      section: AppSection.about,
      label: 'Acerca de',
      icon: Icons.info_outline_rounded,
    ),
  ];

  void _handleNavSelect(
    BuildContext context,
    WidgetRef ref,
    AppSection section,
  ) {
    if (section == AppSection.settings) {
      showSettingsDialog(context);
      return;
    }
    if (section == AppSection.about) {
      showAboutDialogModal(context);
      return;
    }
    ref.read(currentSectionProvider.notifier).select(section);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final currentSection = ref.watch(currentSectionProvider);
    final rightSidebarOpen = ref.watch(rightSidebarOpenProvider);
    final leftExpanded = ref.watch(leftSidebarExpandedProvider);
    final summaryPopoverOpen = ref.watch(summaryPopoverOpenProvider);
    final storageNotice = ref.watch(storageNoticeDismissedProvider)
        ? null
        : ref.watch(databaseStorageNoticeProvider);
    final media = MediaQuery.of(context);
    final osTextScale = (media.textScaler.scale(14.0) / 14.0).clamp(0.8, 1.5);
    final fontScaleFactor =
        snapshot.settings.fontSize / AppConstants.defaultFontSize;
    final combinedScaleFactor =
        (osTextScale * fontScaleFactor).clamp(0.75, 1.85);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideDesktop = constraints.maxWidth >= 980;
        final isMediumTablet =
            constraints.maxWidth >= 640 && constraints.maxWidth < 980;
        final isMobile = constraints.maxWidth < 640;

        final bodyContent = _buildSectionContent(
          currentSection: currentSection,
          isWideDesktop: isWideDesktop,
        );

        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(combinedScaleFactor),
          ),
          child: Scaffold(
          appBar: _buildAppBar(
            context,
            ref,
            palette,
            isCompactHeader:
                constraints.maxWidth < (860 * combinedScaleFactor.clamp(1.0, 1.5)),
          ),
          body: Column(
            children: [
              if (storageNotice != null)
                MaterialBanner(
                  backgroundColor: palette.warning.withValues(alpha: 0.16),
                  content: Text(
                    storageNotice,
                    style: TextStyle(fontSize: 12.5, color: palette.textMain),
                  ),
                  leading: Icon(Icons.folder_off_outlined, color: palette.warning),
                  actions: [
                    TextButton(
                      onPressed: () => showSettingsDialog(context),
                      child: const Text('Ver ruta'),
                    ),
                    TextButton(
                      onPressed: () => ref
                          .read(storageNoticeDismissedProvider.notifier)
                          .dismiss(),
                      child: const Text('Ocultar'),
                    ),
                  ],
                ),
              Expanded(
                child: Row(
                  children: [
                    if (isWideDesktop)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: _DesktopLeftSidebar(
                          currentSection: currentSection,
                          metrics: metrics,
                          isExpanded: leftExpanded,
                          summaryPopoverOpen: summaryPopoverOpen,
                          onToggleExpanded: () {
                            final nextExpanded = !leftExpanded;
                            if (nextExpanded && summaryPopoverOpen) {
                              ref
                                  .read(summaryPopoverOpenProvider.notifier)
                                  .setOpen(false);
                            }
                            ref
                                .read(leftSidebarExpandedProvider.notifier)
                                .setExpanded(nextExpanded);
                          },
                          onToggleSummaryPopover: () => ref
                              .read(summaryPopoverOpenProvider.notifier)
                              .toggle(),
                          onSelect: (section) =>
                              _handleNavSelect(context, ref, section),
                        ),
                      )
                    else if (isMediumTablet)
                      LayoutBuilder(
                        builder: (railCtx, railConstraints) {
                          final idx = _navItems.indexWhere(
                            (item) => item.section == currentSection,
                          );
                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: railConstraints.maxHeight,
                              ),
                              child: IntrinsicHeight(
                                child: NavigationRail(
                                  backgroundColor: palette.sidebarBg,
                                  selectedIndex: idx < 0 ? 0 : idx,
                                  labelType: NavigationRailLabelType.selected,
                                  onDestinationSelected: (selectedIdx) =>
                                      _handleNavSelect(
                                    context,
                                    ref,
                                    _navItems[selectedIdx].section,
                                  ),
                                  destinations: _navItems
                                      .map(
                                        (item) => NavigationRailDestination(
                                          icon: Icon(item.icon),
                                          label: Text(item.label),
                                        ),
                                      )
                                      .toList(growable: false),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 170),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: child,
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(currentSection),
                              child: bodyContent,
                            ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, anim) => FadeTransition(
                                opacity: anim,
                                child: ScaleTransition(
                                  scale: Tween<double>(begin: 0.94, end: 1.0)
                                      .animate(anim),
                                  alignment: Alignment.bottomLeft,
                                  child: child,
                                ),
                              ),
                              child: (isWideDesktop &&
                                      !leftExpanded &&
                                      summaryPopoverOpen)
                                  ? Material(
                                      key: const ValueKey(
                                        'floating_summary_card',
                                      ),
                                      elevation: 10,
                                      shadowColor:
                                          Colors.black.withValues(alpha: 0.35),
                                      color: palette.bgCard,
                                      clipBehavior: Clip.antiAlias,
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        width: 260,
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxHeight:
                                                (constraints.maxHeight - 88)
                                                    .clamp(120.0, 420.0),
                                          ),
                                          child: SingleChildScrollView(
                                            child: ResumenCargaCard(
                                              metrics: metrics,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isWideDesktop)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SizeTransition(
                            sizeFactor: anim,
                            axis: Axis.horizontal,
                            alignment: AlignmentDirectional.centerStart,
                            child: child,
                          ),
                        ),
                        child: (currentSection == AppSection.schedule &&
                                rightSidebarOpen)
                            ? Padding(
                                key: const ValueKey('right_sidebar_panel'),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: UnconstrainedBox(
                                  constrainedAxis: Axis.vertical,
                                  alignment: Alignment.centerLeft,
                                  clipBehavior: Clip.hardEdge,
                                  child: SizedBox(
                                    width: 295,
                                    child: MateriasGruposPanel(
                                      snapshot: snapshot,
                                      onClose: () => ref
                                          .read(
                                            rightSidebarOpenProvider.notifier,
                                          )
                                          .setOpen(false),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isMobile
              ? NavigationBar(
                  selectedIndex: _navItems.indexWhere(
                    (item) => item.section == currentSection,
                  ),
                  onDestinationSelected: (idx) =>
                      _handleNavSelect(context, ref, _navItems[idx].section),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      label: 'Horario',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.star_outline_rounded),
                      label: 'Profes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.library_books_outlined),
                      label: 'Materias',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.tune_rounded),
                      label: 'Ajustes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.info_outline_rounded),
                      label: 'Acerca',
                    ),
                  ],
                )
              : null,
        ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    AppPalette palette, {
    required bool isCompactHeader,
  }) {
    final isDark = snapshot.settings.theme == 'dark';

    return AppBar(
      titleSpacing: 16,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: palette.sidebarBorder),
      ),
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: palette.accentPrimary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: contrastForegroundFor(palette.accentPrimary),
              ),
            ),
            const SizedBox(width: 10),
            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: palette.sidebarText,
                ),
                children: [
                  const TextSpan(text: 'HorarioEscolar'),
                  TextSpan(
                    text: '.app',
                    style: TextStyle(color: palette.accentPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        // El boton rapido alterna unicamente entre Oscuro y Claro
        TextButton.icon(
          onPressed: () async {
            final nextTheme = isDark ? 'light' : 'dark';
            final repo = await ref.read(scheduleRepositoryProvider.future);
            await repo.updateSettings(theme: nextTheme);
          },
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: 18,
          ),
          label: Text(isDark ? 'Claro' : 'Oscuro'),
        ),
        if (!isCompactHeader) ...[
          const SizedBox(width: 4),
          OutlinedButton.icon(
            onPressed: () => BackupActions.resetToSeed(context, ref),
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Recargar'),
          ),
          const SizedBox(width: 6),
          PopupMenuButton<String>(
            tooltip: 'Opciones de respaldo',
            position: PopupMenuPosition.under,
            offset: const Offset(0, 6),
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 340),
            color: palette.bgCard,
            surfaceTintColor: Colors.transparent,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: palette.borderColor),
            ),
            onSelected: (action) {
              if (action == 'import') {
                BackupActions.importBackup(context, ref);
              } else if (action == 'export') {
                BackupActions.exportBackup(context, ref);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'import',
                child: Row(
                  children: [
                    Icon(Icons.upload_file_outlined, size: 17),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cargar Copia (.json)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download_outlined, size: 17),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Guardar Copia (.json)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: palette.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: palette.borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.folder_copy_outlined,
                    size: 16,
                    color: palette.accentPrimary,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Respaldo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.textMain,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: palette.textMuted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ] else
          PopupMenuButton<String>(
            tooltip: 'Opciones de respaldo',
            onSelected: (action) {
              if (action == 'import') {
                BackupActions.importBackup(context, ref);
              } else if (action == 'export') {
                BackupActions.exportBackup(context, ref);
              } else if (action == 'reset') {
                BackupActions.resetToSeed(context, ref);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'import',
                child: Text('Cargar Copia (.json)'),
              ),
              PopupMenuItem(
                value: 'export',
                child: Text('Guardar Copia (.json)'),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Text('Restablecer ejemplo'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSectionContent({
    required AppSection currentSection,
    required bool isWideDesktop,
  }) {
    switch (currentSection) {
      case AppSection.schedule:
        return ScheduleScreen(
          snapshot: snapshot,
          metrics: metrics,
          isWideDesktop: isWideDesktop,
        );
      case AppSection.professors:
        return ProfessorsScreen(snapshot: snapshot);
      case AppSection.manage:
        return ManageSubjectsScreen(snapshot: snapshot);
      case AppSection.settings:
        return SettingsScreen(snapshot: snapshot);
      case AppSection.about:
        return const AboutScreen();
    }
  }
}

class _DesktopLeftSidebar extends StatelessWidget {
  const _DesktopLeftSidebar({
    required this.currentSection,
    required this.metrics,
    required this.isExpanded,
    required this.summaryPopoverOpen,
    required this.onToggleExpanded,
    required this.onToggleSummaryPopover,
    required this.onSelect,
  });

  final AppSection currentSection;
  final ScheduleMetrics metrics;
  final bool isExpanded;
  final bool summaryPopoverOpen;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleSummaryPopover;
  final ValueChanged<AppSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    // Se separa AnimatedContainer (solo ancho) de Container/DecoratedBox para
    // evitar que el color del panel izquierdo tarde mas que el resto al cambiar tema.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: isExpanded ? 276 : 74,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.sidebarBg,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
          border: Border(
            top: BorderSide(color: palette.sidebarBorder),
            right: BorderSide(color: palette.sidebarBorder),
            bottom: BorderSide(color: palette.sidebarBorder),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showExpanded = isExpanded && constraints.maxWidth >= 205;

            return Column(
              children: [
                // Cabecera del menu tipo hamburguesa
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    showExpanded ? 14 : 10,
                    10,
                    showExpanded ? 10 : 10,
                    6,
                  ),
                  child: showExpanded
                      ? Row(
                          children: [
                            Text(
                              'Menu',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: palette.textMuted,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Plegar menu',
                              onPressed: onToggleExpanded,
                              icon: Icon(
                                Icons.menu_open_rounded,
                                size: 22,
                                color: palette.sidebarText,
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Tooltip(
                            message: 'Desplegar menu',
                            child: _SidebarIconBoxButton(
                              icon: Icons.menu_rounded,
                              selected: false,
                              onTap: onToggleExpanded,
                            ),
                          ),
                        ),
                ),
                Divider(height: 1, color: palette.sidebarBorder),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: showExpanded ? 12 : 10,
                      vertical: 10,
                    ),
                    children: [
                      for (final item in AppShell._navItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: showExpanded
                              ? _SidebarNavButton(
                                  label: item.label,
                                  icon: item.icon,
                                  selected: item.section == currentSection,
                                  onTap: () => onSelect(item.section),
                                )
                              : Center(
                                  child: Tooltip(
                                    message: item.label,
                                    child: _SidebarIconBoxButton(
                                      icon: item.icon,
                                      selected: item.section == currentSection,
                                      onTap: () => onSelect(item.section),
                                    ),
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.sidebarBorder),
                // Resumen de Carga fijado en la parte inferior con transicion fluida
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: child,
                    ),
                    child: showExpanded
                        ? UnconstrainedBox(
                            key: const ValueKey('expanded_summary'),
                            constrainedAxis: Axis.vertical,
                            alignment: Alignment.bottomLeft,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: 275,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight:
                                      (constraints.maxHeight * 0.48).clamp(
                                    110.0,
                                    360.0,
                                  ),
                                ),
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(12),
                                  child: ResumenCargaCard(metrics: metrics),
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            key: const ValueKey('collapsed_summary_btn'),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Tooltip(
                                message: summaryPopoverOpen
                                    ? 'Ocultar Resumen de Carga'
                                    : 'Mostrar Resumen de Carga',
                                child: _SidebarSummaryToggleButton(
                                  active: summaryPopoverOpen,
                                  hasCollisions: metrics.hasCollisions,
                                  onTap: onToggleSummaryPopover,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SidebarIconBoxButton extends StatelessWidget {
  const _SidebarIconBoxButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Material(
      color: selected ? palette.bgHover : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(color: palette.borderLight)
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 24,
            color: selected ? palette.accentPrimary : palette.sidebarText,
          ),
        ),
      ),
    );
  }
}

class _SidebarSummaryToggleButton extends StatelessWidget {
  const _SidebarSummaryToggleButton({
    required this.active,
    required this.hasCollisions,
    required this.onTap,
  });

  final bool active;
  final bool hasCollisions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final statusColor = hasCollisions ? palette.danger : palette.success;

    return Material(
      color: active
          ? palette.accentLight
          : palette.bgCard.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? palette.accentPrimary : palette.borderColor,
              width: active ? 1.6 : 1.0,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                active
                    ? Icons.analytics_rounded
                    : Icons.analytics_outlined,
                size: 24,
                color: active ? palette.accentPrimary : palette.sidebarText,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.sidebarBg, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarNavButton extends StatelessWidget {
  const _SidebarNavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Material(
      color: selected ? palette.bgHover : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 3,
                height: selected ? 18 : 0,
                margin: EdgeInsets.only(right: selected ? 8 : 0),
                decoration: BoxDecoration(
                  color: palette.accentPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(
                icon,
                size: 20,
                color: selected ? palette.accentPrimary : palette.sidebarText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? palette.textMain : palette.sidebarText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
