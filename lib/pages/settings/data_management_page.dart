import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/data/local_backup_service.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import 'attachments/bindings/attachment_transfer_actions.dart';
import '../data/import_page.dart';
import '../data/export_page.dart';
import '../data/full_data_export_page.dart';
import '../category/category_manage_page.dart';
import '../category/category_migration_page.dart';
import '../tag/tag_manage_page.dart';
import 'config_import_export_page.dart';
import 'storage_management_page.dart';
import '../maintenance/orphan_cleanup_page.dart';

class DataManagementPage extends ConsumerStatefulWidget {
  const DataManagementPage({super.key});
  @override
  ConsumerState<DataManagementPage> createState() => _DataManagementPageState();
}

class _DataManagementPageState extends ConsumerState<DataManagementPage>
    with AttachmentTransferActions<DataManagementPage> {
  bool _backingUp = false;
  bool _restoring = false;

  void open(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _backupLocally() async {
    if (_backingUp || _restoring) return;
    setState(() => _backingUp = true);
    try {
      final db = ref.read(databaseProvider);
      await LocalBackupService.backupAndShare(db);
      if (mounted) {
        showBeeToast(context, 'Local backup created.', tone: BeeTone.success);
      }
    } catch (e) {
      if (mounted) {
        showBeeToast(context, 'Backup failed: $e', tone: BeeTone.error);
      }
    } finally {
      if (mounted) setState(() => _backingUp = false);
    }
  }

  Future<void> _restoreLocally() async {
    if (_backingUp || _restoring) return;
    setState(() => _restoring = true);
    try {
      final file = await LocalBackupService.pickAndValidateBackup();
      if (file == null || !mounted) return;
      final confirmed = await showBeeConfirm(
        context,
        title: 'Restore Local Backup?',
        message:
            'This will replace all current local data with the selected backup file. Please restart the app after restoring.',
        confirmLabel: 'Restore',
        cancelLabel: AppLocalizations.of(context).commonCancel,
        danger: true,
      );
      if (!confirmed || !mounted) return;
      final db = ref.read(databaseProvider);
      await LocalBackupService.restoreFromFile(db, file);
      if (!mounted) return;
      await showBeeDialog<void>(
        context,
        title: 'Restore Complete',
        child: const Text(
          'Your local database has been restored. Please close and reopen the app to load all restored data.',
        ),
        actions: [
          BeeButton(
            label: AppLocalizations.of(context).commonOk,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } catch (e) {
      if (mounted) {
        showBeeToast(context, 'Restore failed: $e', tone: BeeTone.error);
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        p = ref.watch(importProgressProvider);
    final complete = !p.running && p.total > 0,
        allOk = complete && p.done == p.total && p.fail == 0;
    Widget menu(String title, String icon, Widget page, [String? subtitle]) =>
        BeeMenuRow(
            title: title,
            subtitle: subtitle,
            leading: BeeLineIcon(icon, size: 20),
            onTap: () => open(page));
    Widget section(String title, List<Widget> children) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(2, 20, 2, 9),
              child: Text(title,
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor))),
          BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Column(children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const BeeDivider(inset: 12, height: .6),
                  children[i]
                ]
              ]))
        ]);
    final importTitle = p.running
        ? l.mineImportProgressTitle
        : complete
            ? l.mineImportCompleteTitle
            : l.mineImport;
    final importSubtitle = p.running
        ? l.mineImportProgressSubtitle(p.done, p.fail, p.ok, p.total)
        : allOk
            ? l.mineImportCompleteAllSuccess
            : complete
                ? '${l.commonSuccess} ${p.ok}，${l.commonFailed} ${p.fail}'
                : null;
    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(
          title: l.dataManagementPageTitle, leading: const BackButton()),
      Expanded(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 24),
              children: [
            Text(l.dataManagementAttachmentHint,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: Theme.of(context).hintColor)),
            section('Local Backup & Restore', [
              BeeMenuRow(
                title: _backingUp ? 'Creating Backup...' : 'Backup Database Locally',
                subtitle: 'Save a full copy of your local SQLite database',
                leading: const BeeLineIcon('Database', size: 20),
                onTap: _backingUp || _restoring ? null : _backupLocally,
              ),
              BeeMenuRow(
                title: _restoring ? 'Restoring...' : 'Restore from Local Backup',
                subtitle: 'Pick a .sqlite backup file to replace local data',
                leading: const BeeLineIcon('RotateCcw', size: 20),
                onTap: _backingUp || _restoring ? null : _restoreLocally,
              ),
            ]),
            section(l.v4DataBills, [
              const FullDataExportEntry(),
              BeeFileTransferStatus(
                  title: importTitle,
                  subtitle: importSubtitle,
                  leading: BeeLineIcon(
                      p.running
                          ? 'FileUp'
                          : allOk
                              ? 'CircleCheck'
                              : complete
                                  ? 'Info'
                                  : 'FileUp',
                      size: 20),
                  state: p.running
                      ? BeeFileTaskState.running
                      : allOk
                          ? BeeFileTaskState.success
                          : complete
                              ? BeeFileTaskState.partial
                              : BeeFileTaskState.ready,
                  progress: p.total == 0 ? null : p.done / p.total,
                  progressLabel: importSubtitle,
                  animateCompletion: allOk,
                  onTap: !p.running && p.total == 0
                      ? () => open(const ImportPage())
                      : null),
              menu(l.mineExport, 'FileDown', const ExportPage())
            ]),
            section(l.v4DataCategories, [
              menu(l.mineCategoryManagement, 'Shapes',
                  const CategoryManagePage(), l.mineCategoryManagementSubtitle),
              menu(
                  l.mineCategoryMigration,
                  'ArrowLeftRight',
                  const CategoryMigrationPage(),
                  l.mineCategoryMigrationSubtitle),
              menu(l.tagManageTitle, 'Tags', const TagManagePage(),
                  l.tagManageSubtitle)
            ]),
            section(l.v4DataConfiguration, [
              menu(l.configImportExportTitle, 'FileCog',
                  const ConfigImportExportPage(), l.configImportExportSubtitle),
              menu(l.storageManagementTitle, 'HardDrive',
                  const StorageManagementPage(), l.storageManagementSubtitle),
              menu(l.maintenanceOrphanCleanupTitle, 'BrushCleaning',
                  const OrphanCleanupPage(), l.maintenanceOrphanCleanupSubtitle)
            ]),
            section(l.v4DataAttachments, [
              BeeMenuRow(
                  title: l.attachmentPreview,
                  leading: const BeeLineIcon('Eye', size: 20),
                  onTap: isExporting ? null : previewExportAttachments),
              BeeFileTransferStatus(
                  title: l.attachmentExportTitle,
                  subtitle: l.attachmentExportSubtitle,
                  leading: const BeeLineIcon('Archive', size: 20),
                  state: isExporting
                      ? BeeFileTaskState.running
                      : BeeFileTaskState.ready,
                  onTap: exportAttachmentsAction,
                  onPreview: isExporting ? null : previewExportAttachments,
                  previewLabel: l.attachmentPreview,
                  progress:
                      exportTotal == 0 ? null : exportProgress / exportTotal,
                  progressLabel:
                      exportAttachmentCount > 0 || exportIconCount > 0
                          ? l.attachmentExportProgressDetail(
                              exportAttachmentCount,
                              exportIconCount,
                              exportProgress,
                              exportTotal)
                          : l.attachmentExportProgress(
                              exportProgress, exportTotal)),
              BeeFileTransferStatus(
                  title: l.attachmentImportTitle,
                  subtitle: l.attachmentImportSubtitle,
                  leading: const BeeLineIcon('FolderInput', size: 20),
                  state: isImporting
                      ? BeeFileTaskState.running
                      : BeeFileTaskState.ready,
                  onTap: selectAttachmentImportFile,
                  progress:
                      importTotal == 0 ? null : importProgress / importTotal,
                  progressLabel:
                      l.attachmentImportProgress(importProgress, importTotal))
            ]),
          ]))
    ]));
  }
}
