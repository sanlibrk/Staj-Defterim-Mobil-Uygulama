import 'dart:io';

import 'package:flutter/foundation.dart';
// Flutter 3.38+ compatibility while the newer SDK migrates this library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'docx.dart';
import 'journal.dart';
import 'recovery.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StajApp());
}

const _turkish = Locale('tr', 'TR');
const _files = MethodChannel('com.sanlibrk.stajdefteri/files');

class StajApp extends StatelessWidget {
  final Journal? journal;
  const StajApp({super.key, this.journal});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Staj Defteri',
    debugShowCheckedModeBanner: false,
    locale: _turkish,
    supportedLocales: const [_turkish],
    // ignore: deprecated_member_use
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    home: journal == null ? const _Boot() : Home(journal!),
  );
  ThemeData theme(Brightness b) {
    final dark = b == Brightness.dark;
    final background = dark ? Colors.black : const Color(0xfff2f2f7);
    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff007aff),
          brightness: b,
        ).copyWith(
          primary: dark ? const Color(0xff5baaff) : const Color(0xff0066cf),
          surface: dark ? const Color(0xff1c1c1e) : Colors.white,
        );
    return ThemeData(
      colorScheme: colors,
      brightness: b,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: dark ? Colors.white24 : Colors.black12,
        space: 1,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _Boot extends StatefulWidget {
  const _Boot();
  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late Future<Journal> opening = _open();
  Future<void> _recover(Journal journal) async {
    final storage = DraftRecovery(journal);
    try {
      if (!Platform.isAndroid) return;
      final draft = await storage.read();
      final result = await ImagePicker().retrieveLostData();
      if (draft == null || !mounted) return;
      final internship = journal.record(draft.internshipId);
      if (internship == null) {
        await storage.clear();
        return;
      }
      final base =
          internship.entries.where((e) => e.id == draft.entry.id).firstOrNull ??
          JournalEntry(id: draft.entry.id, date: draft.entry.date);
      final photos = draft.entry.photos.toList();
      final images = {...draft.images};
      var failed = result.exception != null;
      for (final file in result.files ?? <XFile>[]) {
        try {
          final bytes = await compute(normalizedJpeg, await file.readAsBytes());
          final photo = JournalPhoto();
          photos.add(photo);
          images[photo.id] = bytes;
        } catch (_) {
          failed = true;
        }
      }
      if (!mounted) return;
      final old = draft.entry;
      final recovered = EditorDraft(
        draft.internshipId,
        JournalEntry(
          id: old.id,
          date: old.date,
          work: old.work,
          method: old.method,
          result: old.result,
          learning: old.learning,
          photos: photos,
        ),
        draft.isNew,
        images,
      );
      await storage.write(recovered);
      if (!mounted) return;
      await openPage(
        context,
        Detail(journal, draft.internshipId, recovered: (recovered, base)),
      );
      if (failed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bazı fotoğraflar geri yüklenemedi. Tekrar seçebilirsiniz.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kaydedilmemiş günlük taslağı açılamadı.'),
          ),
        );
      }
    }
  }

  Future<Journal> _open() async {
    final base = await getApplicationSupportDirectory();
    final journal = Journal(Directory('${base.path}/journal'));
    await journal.open();
    if (journal.error == null) {
      try {
        final cache = await getTemporaryDirectory();
        final old = Directory('${cache.path}/StajDefteriExports');
        if (await old.exists()) await old.delete(recursive: true);
      } on FileSystemException {
        /* best-effort cache cleanup */
      }
    }
    if (journal.error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _recover(journal);
      });
    }
    return journal;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: opening,
    builder: (context, snapshot) {
      if (snapshot.hasData) return Home(snapshot.data!);
      return Scaffold(
        appBar: AppBar(title: const Text('Staj Defteri')),
        body: snapshot.hasError
            ? EmptyState(
                Icons.error_outline,
                'Staj defteri açılamadı',
                'Cihaz depolamasını kontrol edin.',
                action: TextButton(
                  onPressed: () => setState(() => opening = _open()),
                  child: const Text('Yeniden dene'),
                ),
              )
            : const ProgressState('Staj defteri açılıyor'),
      );
    },
  );
}

class ProgressState extends StatelessWidget {
  final String label;
  const ProgressState(this.label, {super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 14),
        Text(label, textAlign: TextAlign.center),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, description;
  final Widget? action;
  const EmptyState(
    this.icon,
    this.title,
    this.description, {
    super.key,
    this.action,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    ),
  );
}

class Group extends StatelessWidget {
  final String? title;
  final Widget? footer;
  final List<Widget> children;
  const Group(this.title, this.children, {super.key, this.footer});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 7),
          child: Semantics(
            header: true,
            child: Text(
              title!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i != 0) const Divider(indent: 16),
              children[i],
            ],
          ],
        ),
      ),
      if (footer != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: footer!,
        ),
      const SizedBox(height: 22),
    ],
  );
}

Widget pageList(List<Widget> children) => SafeArea(
  top: false,
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
        children: children,
      ),
    ),
  ),
);

Future<bool> confirm(
  BuildContext context,
  String title,
  String text,
  String button, {
  String cancel = 'Vazgeç',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: text.isEmpty ? null : Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(button),
          ),
        ],
      ),
    ) ??
    false;
Future<void> showFailure(BuildContext context, Object error) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İşlem tamamlanamadı'),
        content: Text(
          error is JournalException
              ? error.message
              : 'Bir hata oluştu. Yeniden deneyin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
Future<String?> pickDay(BuildContext context, String current) async {
  final value = readDay(current);
  final selected = await showDatePicker(
    context: context,
    initialDate: value,
    firstDate: DateTime(1),
    lastDate: DateTime(9999, 12, 31),
    locale: _turkish,
  );
  return selected == null ? null : localDay(selected);
}

Future<void> openPage(BuildContext context, Widget page) => Navigator.of(
  context,
).push<void>(MaterialPageRoute(builder: (_) => page, fullscreenDialog: true));

class Home extends StatelessWidget {
  final Journal journal;
  const Home(this.journal, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: journal,
    builder: (context, _) {
      void add() =>
          openPage(context, InternshipEditor(journal, Internship(), true));
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Gizlilik',
            icon: const Icon(Icons.front_hand_outlined),
            onPressed: () => openPage(context, const PrivacyPage()),
          ),
          actions: [
            IconButton(
              tooltip: 'Staj ekle',
              onPressed: journal.loading || journal.error != null ? null : add,
              icon: const Icon(Icons.add),
            ),
          ],
          title: const Text(
            'Staj Defteri',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: journal.loading
            ? const ProgressState('Staj defteri açılıyor')
            : journal.error != null
            ? EmptyState(
                Icons.error_outline,
                'Staj defteri açılamadı',
                journal.error!,
                action: TextButton(
                  onPressed: journal.open,
                  child: const Text('Yeniden dene'),
                ),
              )
            : journal.records.isEmpty
            ? EmptyState(
                Icons.menu_book_outlined,
                'Henüz staj yok',
                'Staj bilgilerinizi ekleyip günlük kayıtlarınızı tutmaya başlayın.',
                action: FilledButton(
                  onPressed: add,
                  child: const Text('Staj ekle'),
                ),
              )
            : pageList([
                Group('Stajlarım', [
                  for (final item in journal.records)
                    RecordRow(
                      key: ValueKey(item.id),
                      title: item.workplace,
                      subtitle: item.range,
                      edit: () => openPage(context, Detail(journal, item.id)),
                      remove: () async {
                        if (!await confirm(
                          context,
                          'Staj silinsin mi?',
                          '“${item.workplace}” stajı, günlük kayıtları ve fotoğraflarıyla birlikte silinecek.',
                          'Stajı sil',
                        )) {
                          return;
                        }
                        try {
                          await journal.deleteInternship(item.id);
                        } catch (e) {
                          if (context.mounted) await showFailure(context, e);
                        }
                      },
                    ),
                ]),
              ]),
      );
    },
  );
}

class RecordRow extends StatelessWidget {
  final String title, subtitle;
  final String? photoCount;
  final VoidCallback edit;
  final Future<void> Function() remove;
  const RecordRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.photoCount,
    required this.edit,
    required this.remove,
  });
  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey(key),
    direction: DismissDirection.endToStart,
    // Keep the widget in place until delete succeeds, even if disk is full.
    confirmDismiss: (_) async {
      await remove();
      return false;
    },
    background: Container(
      color: Theme.of(context).colorScheme.error,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    ),
    child: ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: edit,
      subtitle: subtitle.isEmpty && photoCount == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle.isNotEmpty)
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (photoCount != null)
                  Text(
                    photoCount!,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
      trailing: PopupMenuButton<String>(
        tooltip: '$title: işlemler',
        onSelected: (_) => remove(),
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'delete', child: Text('Sil')),
        ],
      ),
    ),
  );
}

class Detail extends StatefulWidget {
  final Journal journal;
  final String id;
  final (EditorDraft, JournalEntry)? recovered;
  const Detail(this.journal, this.id, {super.key, this.recovered});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  Journal get journal => widget.journal;
  String get id => widget.id;
  @override
  void initState() {
    super.initState();
    final recovery = widget.recovered;
    if (recovery != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          openPage(
            context,
            EntryEditor(
              journal,
              id,
              recovery.$2,
              recovery.$1.isNew,
              recovered: recovery.$1,
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: journal,
    builder: (context, _) {
      final item = journal.record(id);
      if (item == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            Icons.menu_book_outlined,
            'Staj bulunamadı',
            '',
          ),
        );
      }
      final records = item.entries.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return Scaffold(
        appBar: AppBar(title: Text(item.workplace)),
        body: pageList([
          Group('Staj bilgileri', [
            _label('Öğrenci', item.studentName),
            if (item.school.isNotEmpty) _label('Okul', item.school),
            if (item.department.isNotEmpty) _label('Bölüm', item.department),
            if (item.studentNumber.isNotEmpty)
              _label('Öğrenci numarası', item.studentNumber),
            _label('Staj dönemi', item.range),
            _action(
              context,
              'Staj bilgilerini düzenle',
              Icons.edit_outlined,
              () => openPage(context, InternshipEditor(journal, item, false)),
            ),
            _action(
              context,
              'Word belgesi oluştur',
              Icons.ios_share,
              () => openPage(context, ExportPage(journal, item)),
            ),
          ]),
          Group('Günlük kayıtları', [
            _action(
              context,
              'Günlük kayıt ekle',
              Icons.add_circle_outline,
              () => openPage(
                context,
                EntryEditor(journal, id, JournalEntry(), true),
              ),
            ),
            if (records.isEmpty)
              const ListTile(
                title: Text('Bu staja henüz günlük kayıt eklenmedi.'),
              ),
            for (final entry in records)
              RecordRow(
                key: ValueKey(entry.id),
                title: dayLabel(entry.date),
                subtitle: entry.fields.firstWhere(
                  (s) => s.trim().isNotEmpty,
                  orElse: () => '',
                ),
                photoCount: entry.photos.isEmpty
                    ? null
                    : '${entry.photos.length} fotoğraf',
                edit: () =>
                    openPage(context, EntryEditor(journal, id, entry, false)),
                remove: () async {
                  if (!await confirm(
                    context,
                    'Günlük kayıt silinsin mi?',
                    '${dayLabel(entry.date)} tarihli kayıt, fotoğraflarıyla birlikte silinecek.',
                    'Günlük kaydı sil',
                  )) {
                    return;
                  }
                  try {
                    await journal.deleteEntry(id, entry.id);
                  } catch (e) {
                    if (context.mounted) await showFailure(context, e);
                  }
                },
              ),
          ]),
        ]),
      );
    },
  );
}

Widget _label(String label, String val) =>
    ListTile(title: Text(label), subtitle: Text(val));
Widget _action(
  BuildContext c,
  String text,
  IconData icon,
  VoidCallback? action,
) => ListTile(
  onTap: action,
  title: Text(text),
  leading: Icon(icon),
  textColor: Theme.of(c).colorScheme.primary,
  iconColor: Theme.of(c).colorScheme.primary,
);

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  static const _privacy = String.fromEnvironment('STAJ_PRIVACY_POLICY_URL');
  static const _support = String.fromEnvironment('STAJ_SUPPORT_URL');
  @override
  Widget build(BuildContext context) {
    final urls = {'Gizlilik politikası': _privacy, 'Destek': _support};
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Gizlilik'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Bitti'),
          ),
        ],
      ),
      body: pageList([
        const Group('Cihazdaki kayıtlar', [
          ListTile(
            title: Text(
              'Staj bilgileriniz, günlükleriniz ve eklediğiniz fotoğraflar cihazdaki özel uygulama alanında saklanır. Uygulama kayıtları Android yedeklemelerine dahil edilmez.',
            ),
          ),
        ]),
        const Group('Fotoğraf ve kamera', [
          ListTile(
            title: Text(
              'Fotoğraf seçici yalnızca sizin seçtiğiniz görselleri verir. Fotoğraf çekmek istediğinizde cihazın kamera uygulaması açılır.',
            ),
          ),
        ]),
        const Group('Word belgeleri ve silme', [
          ListTile(
            title: Text(
              'Word belgesi cihazda hazırlanır. Dosyayı kaydedeceğiniz yeri veya alıcıyı siz seçersiniz. Dışa aktardığınız kopyaları, kaydettiğiniz konumdan silebilirsiniz.',
            ),
          ),
        ]),
        if (urls.values.any(_valid))
          Group(null, [
            for (final e in urls.entries)
              if (_valid(e.value))
                _action(context, e.key, Icons.open_in_new, () async {
                  try {
                    if (!await launchUrl(
                      Uri.parse(e.value),
                      mode: LaunchMode.externalApplication,
                    )) {
                      throw const JournalException('Bağlantı açılamadı.');
                    }
                  } catch (e) {
                    if (context.mounted) await showFailure(context, e);
                  }
                }),
          ]),
      ]),
    );
  }

  static bool _valid(String value) {
    final uri = Uri.tryParse(value);
    return uri?.scheme == 'https' && (uri?.host.isNotEmpty ?? false);
  }
}

abstract class EditorState<T extends StatefulWidget> extends State<T> {
  bool busy = false;
  bool closing = false;
  bool get dirty;
  Future<void> maybeClose() async {
    if (busy || closing) return;
    if (dirty &&
        !await confirm(
          context,
          'Kaydedilmemiş değişiklikler silinsin mi?',
          '',
          'Değişiklikleri sil',
          cancel: 'Düzenlemeye dön',
        )) {
      return;
    }
    finish();
  }

  void finish() {
    if (!mounted) return;
    setState(() => closing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> saving(Future<void> Function() save) async {
    if (busy || closing) return;
    setState(() => busy = true);
    try {
      await save();
      finish();
    } catch (e) {
      if (mounted) await showFailure(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget frame(
    String title,
    bool canSave,
    VoidCallback save,
    List<Widget> body,
  ) => PopScope<void>(
    canPop: closing || (!dirty && !busy),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) maybeClose();
    },
    child: Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        leadingWidth: 84,
        leading: TextButton(
          onPressed: busy || closing ? null : maybeClose,
          child: const Text('Vazgeç'),
        ),
        actions: [
          TextButton(
            onPressed: canSave && !busy && !closing ? save : null,
            child: const Text('Kaydet'),
          ),
        ],
      ),
      body: AbsorbPointer(absorbing: busy || closing, child: pageList(body)),
    ),
  );
}

class InternshipEditor extends StatefulWidget {
  final Journal journal;
  final Internship original;
  final bool isNew;
  const InternshipEditor(this.journal, this.original, this.isNew, {super.key});
  @override
  State<InternshipEditor> createState() => _InternshipEditorState();
}

class _InternshipEditorState extends EditorState<InternshipEditor> {
  late final initial = [
    widget.original.studentName,
    widget.original.school,
    widget.original.department,
    widget.original.studentNumber,
    widget.original.workplace,
  ];
  late final controllers = initial
      .map((s) => TextEditingController(text: s))
      .toList();
  late String start = widget.original.startDate, end = widget.original.endDate;
  @override
  bool get dirty =>
      start != widget.original.startDate ||
      end != widget.original.endDate ||
      !listEquals(initial, controllers.map((c) => c.text).toList());
  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> date(bool first) async {
    final chosen = await pickDay(context, first ? start : end);
    if (chosen != null && mounted) {
      setState(() {
        if (first) {
          start = chosen;
        } else {
          end = chosen;
        }
      });
    }
  }

  Widget field(int i, String label, {List<String>? hints}) => TextField(
    controller: controllers[i],
    onChanged: (_) => setState(() {}),
    autofillHints: hints,
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(labelText: label),
  );
  @override
  Widget build(BuildContext context) {
    final invalid = end.compareTo(start) < 0;
    return frame(
      widget.isNew ? 'Yeni staj' : 'Stajı düzenle',
      !invalid &&
          controllers[0].text.trim().isNotEmpty &&
          controllers[4].text.trim().isNotEmpty,
      () => saving(
        () => widget.journal.saveInternship(
          Internship(
            id: widget.original.id,
            studentName: controllers[0].text,
            school: controllers[1].text,
            department: controllers[2].text,
            studentNumber: controllers[3].text,
            workplace: controllers[4].text,
            startDate: start,
            endDate: end,
          ),
        ),
      ),
      [
        Group('Öğrenci bilgileri', [
          field(0, 'Ad soyad', hints: const [AutofillHints.name]),
          field(1, 'Okul'),
          field(2, 'Bölüm'),
          field(3, 'Öğrenci numarası'),
        ], footer: const Text('Ad soyad ve staj yeri zorunludur.')),
        Group(
          'Staj bilgileri',
          [
            field(
              4,
              'Staj yeri',
              hints: const [AutofillHints.organizationName],
            ),
            _dateRow('Başlangıç', start, () => date(true)),
            _dateRow('Bitiş', end, () => date(false)),
          ],
          footer: invalid
              ? Text(
                  'Bitiş tarihi başlangıç tarihinden önce olamaz.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              : null,
        ),
      ],
    );
  }
}

Widget _dateRow(String title, String day, VoidCallback action) => ListTile(
  title: Text(title),
  subtitle: Text(dayLabel(day)),
  trailing: const Icon(Icons.calendar_today_outlined),
  onTap: action,
);

class EntryEditor extends StatefulWidget {
  final Journal journal;
  final String internshipId;
  final JournalEntry original;
  final bool isNew;
  final EditorDraft? recovered;
  const EntryEditor(
    this.journal,
    this.internshipId,
    this.original,
    this.isNew, {
    super.key,
    this.recovered,
  });
  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends EditorState<EntryEditor> {
  JournalEntry get initial => widget.recovered?.entry ?? widget.original;
  late String date = initial.date;
  late final fieldControllers = initial.fields
      .map((x) => TextEditingController(text: x))
      .toList();
  late final photos = initial.photos
      .map((x) => _PhotoDraft(x.id, x.caption, widget.recovered?.images[x.id]))
      .toList();
  late bool hasDraft = widget.recovered != null;
  EditorDraft _draft() => EditorDraft(
    widget.internshipId,
    JournalEntry(
      id: widget.original.id,
      date: date,
      work: fieldControllers[0].text,
      method: fieldControllers[1].text,
      result: fieldControllers[2].text,
      learning: fieldControllers[3].text,
      photos: photos
          .map((p) => JournalPhoto(id: p.id, caption: p.caption.text))
          .toList(),
    ),
    widget.isNew,
    {
      for (final p in photos)
        if (p.bytes != null) p.id: p.bytes!,
    },
  );
  Future<void> _writeDraft() async {
    await DraftRecovery(widget.journal).write(_draft());
    if (mounted) setState(() => hasDraft = true);
  }

  Future<void> _clearDraft() async {
    if (!hasDraft) return;
    try {
      await DraftRecovery(widget.journal).clear();
    } on FileSystemException {
      /* retain in case a later retry can remove it */
    }
    if (mounted) setState(() => hasDraft = false);
  }

  @override
  Future<void> maybeClose() async {
    if (busy || closing) return;
    if (dirty &&
        !await confirm(
          context,
          'Kaydedilmemiş değişiklikler silinsin mi?',
          '',
          'Değişiklikleri sil',
          cancel: 'Düzenlemeye dön',
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => busy = true);
    await _clearDraft();
    finish();
  }

  final _removed = <_PhotoDraft>[];
  bool importing = false;
  @override
  bool get dirty =>
      hasDraft ||
      date != widget.original.date ||
      !listEquals(
        fieldControllers.map((c) => c.text).toList(),
        widget.original.fields,
      ) ||
      !listEquals(
        photos.map((p) => (p.id, p.caption.text)).toList(),
        widget.original.photos.map((p) => (p.id, p.caption)).toList(),
      );
  @override
  void dispose() {
    for (final c in fieldControllers) {
      c.dispose();
    }
    for (final p in [...photos, ..._removed]) {
      p.caption.dispose();
    }
    super.dispose();
  }

  Future<void> chooseDay() async {
    final picked = await pickDay(context, date);
    if (mounted && picked != null) setState(() => date = picked);
  }

  Future<void> pick(bool camera) async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      importing = true;
    });
    try {
      await _writeDraft();
      final picker = ImagePicker();
      final List<XFile> candidates;
      if (camera) {
        final file = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 2000,
          maxHeight: 2000,
        );
        candidates = [?file];
      } else {
        candidates = await picker.pickMultiImage(
          maxWidth: 2000,
          maxHeight: 2000,
        );
      }
      var failed = 0;
      for (final file in candidates) {
        try {
          final bytes = await compute(normalizedJpeg, await file.readAsBytes());
          if (!mounted) return;
          setState(() => photos.add(_PhotoDraft(uuid.v4(), '', bytes)));
        } catch (_) {
          failed++;
        }
      }
      if (candidates.isNotEmpty && mounted) await _writeDraft();
      if (failed > 0 && mounted) {
        await showFailure(
          context,
          JournalException(
            '$failed fotoğraf yüklenemedi. Kaynağından erişilebildiğini kontrol edip tekrar seçin.',
          ),
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        await showFailure(
          context,
          JournalException(
            e.code == 'camera_access_denied'
                ? 'Fotoğraf çekmek için kamera erişimine izin verin.'
                : camera
                ? 'Bu cihazda kamera açılamadı.'
                : 'Fotoğraf seçici açılamadı.',
          ),
        );
      }
    } catch (e) {
      if (mounted) await showFailure(context, e);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          importing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => frame(
    widget.isNew ? 'Yeni günlük kayıt' : 'Günlüğü düzenle',
    true,
    () => saving(() async {
      final draft = _draft();
      await widget.journal.saveEntry(
        widget.internshipId,
        draft.entry,
        draft.images,
      );
      await _clearDraft();
    }),
    [
      Group(null, [_dateRow('Tarih', date, chooseDay)]),
      for (var i = 0; i < fields.length; i++)
        Group(fields[i], [
          TextField(
            controller: fieldControllers[i],
            minLines: 4,
            maxLines: 12,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(hintText: fields[i]),
          ),
        ]),
      Group('Fotoğraflar', [
        for (var i = 0; i < photos.length; i++) _image(photos[i], i + 1),
        _action(
          context,
          'Fotoğraf seç',
          Icons.photo_library_outlined,
          busy ? null : () => pick(false),
        ),
        _action(
          context,
          'Fotoğraf çek',
          Icons.camera_alt_outlined,
          busy ? null : () => pick(true),
        ),
        if (importing)
          const ListTile(
            leading: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(),
            ),
            title: Text('Fotoğraflar hazırlanıyor'),
          ),
      ]),
    ],
  );
  Widget _image(_PhotoDraft p, int index) {
    final failed = Text('Fotoğraf açılamadı');
    return Padding(
      key: ValueKey(p.id),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            width: double.infinity,
            child: p.bytes != null
                ? Image.memory(
                    p.bytes!,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => failed,
                    cacheWidth: 900,
                  )
                : Image.file(
                    widget.journal.photoFile(p.id),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => failed,
                    cacheWidth: 900,
                  ),
          ),
          TextField(
            controller: p.caption,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Fotoğraf açıklaması ($index)',
            ),
          ),
          Semantics(
            label: 'Fotoğraf $index',
            child: TextButton.icon(
              onPressed: () => setState(() {
                photos.remove(p);
                _removed.add(p);
              }),
              icon: const Icon(Icons.delete_outline),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              label: const Text('Fotoğrafı kaldır'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoDraft {
  final String id;
  final TextEditingController caption;
  final Uint8List? bytes;
  _PhotoDraft(this.id, String text, [this.bytes])
    : caption = TextEditingController(text: text);
}

class ExportPage extends StatefulWidget {
  final Journal journal;
  final Internship internship;
  const ExportPage(this.journal, this.internship, {super.key});
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  late Future<String> prepared = _prepare();
  bool transferring = false;
  Future<String> _prepare() async {
    final cache = await getTemporaryDirectory();
    return exportWord(
      widget.internship,
      Directory('${widget.journal.directory.path}/photos'),
      Directory('${cache.path}/StajDefteriExports'),
    );
  }

  Future<void> transfer(String path, bool save) async {
    if (transferring) return;
    setState(() => transferring = true);
    try {
      if (save) {
        final completed = await _files.invokeMethod<bool>('saveDocx', {
          'path': path,
          'name': docxName,
          'mime': docxMime,
        });
        if (completed == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Word belgesi kaydedildi.')),
          );
        }
      } else {
        final box = context.findRenderObject() as RenderBox?;
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(path, mimeType: docxMime)],
            sharePositionOrigin: box == null
                ? null
                : box.localToGlobal(Offset.zero) & box.size,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        await showFailure(
          context,
          const JournalException('Belge aktarılamadı. Yeniden deneyin.'),
        );
      }
    } finally {
      if (mounted) setState(() => transferring = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: prepared,
    builder: (context, snapshot) {
      final working =
          snapshot.connectionState != ConnectionState.done || transferring;
      return PopScope(
        canPop: !working,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Word belgesi'),
            automaticallyImplyLeading: false,
            actions: [
              TextButton(
                onPressed: working ? null : () => Navigator.pop(context),
                child: const Text('Bitti'),
              ),
            ],
          ),
          body: snapshot.hasData
              ? EmptyState(
                  Icons.description_outlined,
                  'Word belgesi hazır',
                  'Dosyayı kaydedebilir veya başka bir uygulamaya gönderebilirsiniz.',
                  action: Column(
                    children: [
                      FilledButton.icon(
                        onPressed: transferring
                            ? null
                            : () => transfer(snapshot.data!, false),
                        icon: const Icon(Icons.ios_share),
                        label: const Text('Paylaş veya kaydet'),
                      ),
                      TextButton.icon(
                        onPressed: transferring
                            ? null
                            : () => transfer(snapshot.data!, true),
                        icon: const Icon(Icons.save_alt),
                        label: const Text('Cihaza kaydet'),
                      ),
                    ],
                  ),
                )
              : snapshot.hasError
              ? EmptyState(
                  Icons.error_outline,
                  'Belge oluşturulamadı',
                  snapshot.error is JournalException
                      ? snapshot.error.toString()
                      : 'Yeniden deneyin.',
                  action: TextButton(
                    onPressed: () => setState(() => prepared = _prepare()),
                    child: const Text('Yeniden dene'),
                  ),
                )
              : const ProgressState('Word belgesi hazırlanıyor'),
        ),
      );
    },
  );
}
