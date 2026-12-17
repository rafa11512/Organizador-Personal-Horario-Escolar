import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    ref.read(currentSectionProvider.notifier).select(section);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final currentSection = ref.watch(currentSectionProvider);
    final rightSidebarOpen = ref.watch(rightSidebarOpenProvider);
    final storageNotice = ref.watch(databaseStorageNoticeProvider);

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

        return Scaffold(
          appBar: _buildAppBar(
            context,
            ref,
            palette,
            isCompactHeader: constraints.maxWidth < 860,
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
                  ],
                ),
              Expanded(
                child: Row(
                  children: [
                    if (isWideDesktop)
                      _DesktopLeftSidebar(
                        currentSection: currentSection,
                        metrics: metrics,
                        onSelect: (section) =>
                            _handleNavSelect(context, ref, section),
                      )
                    else if (isMediumTablet)
                      NavigationRail(
                        backgroundColor: palette.sidebarBg,
                        selectedIndex: _navItems.indexWhere(
                          (item) => item.section == currentSection,
                        ),
                        labelType: NavigationRailLabelType.selected,
                        onDestinationSelected: (idx) => _handleNavSelect(
                          context,
                          ref,
                          _navItems[idx].section,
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
                    Expanded(child: bodyContent),
                    if (isWideDesktop &&
                        currentSection == AppSection.schedule &&
                        rightSidebarOpen)
                      SizedBox(
                        width: 295,
                        child: MateriasGruposPanel(
                          snapshot: snapshot,
                          onClose: () => ref
                              .read(rightSidebarOpenProvider.notifier)
                              .setOpen(false),
                        ),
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
      title: Row(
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
          Flexible(
            child: RichText(
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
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
          ),
        ],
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
          OutlinedButton.icon(
            onPressed: () => BackupActions.importBackup(context, ref),
            icon: const Icon(Icons.upload_file_outlined, size: 17),
            label: const Text('Cargar Copia'),
          ),
          const SizedBox(width: 6),
          FilledButton.tonalIcon(
            onPressed: () => BackupActions.exportBackup(context, ref),
            icon: const Icon(Icons.download_outlined, size: 17),
            label: const Text('Guardar Copia'),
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
    required this.onSelect,
  });

  final AppSection currentSection;
  final ScheduleMetrics metrics;
  final ValueChanged<AppSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: palette.sidebarBg,
        border: Border(right: BorderSide(color: palette.sidebarBorder)),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final item in AppShell._navItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _SidebarNavButton(
                      label: item.label,
                      icon: item.icon,
                      selected: item.section == currentSection,
                      onTap: () => onSelect(item.section),
                    ),
                  ),
                const SizedBox(height: 12),
                ResumenCargaCard(metrics: metrics),
              ],
            ),
          ),
        ],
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
      color: selected ? palette.accentLight : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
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
                    color:
                        selected ? palette.accentPrimary : palette.sidebarText,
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
