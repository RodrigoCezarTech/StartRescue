import 'package:flutter/material.dart';
import '../triage/models.dart';
import '../triage/triage_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onToggleTheme,
    this.onChangeLocale,
  });

  final VoidCallback? onToggleTheme;
  final ValueChanged<Locale>? onChangeLocale;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _nameCtrl   = TextEditingController(text: 'Aluno(a)');
  final _sectorCtrl = TextEditingController(text: 'Turma A');
  final _idCtrl     = TextEditingController(text: '0001');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateDefaultTexts(Localizations.localeOf(context));
  }
  String _lastLanguage = 'pt';

  void _updateDefaultTexts(Locale locale) {
    final newLanguage = locale.languageCode;

    if (newLanguage == _lastLanguage) return;

    const defaultNames = {
      'pt': 'Aluno(a)',
      'en': 'Student',
      'es': 'Alumno(a)',
    };

    const defaultSectors = {
      'pt': 'Turma A',
      'en': 'Class A',
      'es': 'Clase A',
    };

    final oldName = defaultNames[_lastLanguage];
    final oldSector = defaultSectors[_lastLanguage];

    if (_nameCtrl.text == oldName) {
      _nameCtrl.text = defaultNames[newLanguage] ?? 'Student';
    }

    if (_sectorCtrl.text == oldSector) {
      _sectorCtrl.text = defaultSectors[newLanguage] ?? 'Class A';
    }

    _lastLanguage = newLanguage;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _sectorCtrl.dispose();
    _idCtrl.dispose();
    super.dispose();
  }

  void _showFlowchart() {
    final i18n = I18n(Localizations.localeOf(context));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(i18n.flowchart),
        content: Image.asset(
          'assets/images/flowchart.png',
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text('${i18n.flowchart}: ${i18n.t('arquivo não encontrado', 'file not found', 'archivo no encontrado')}'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(i18n.close)),
        ],
      ),
    );
  }


  void _showAbout() {
    final i18n = I18n(Localizations.localeOf(context));

    final privacyUrl = i18n.lang == 'pt'
        ? 'https://rodrigocezartech.github.io/startrescue-privacy/politica.html'
        : 'https://rodrigocezartech.github.io/startrescue-privacy/privacy.html';

    showAboutDialog(
      context: context,
      applicationName: i18n.appTitle,
      applicationVersion: '1.0.0',
      children: [
        Text(i18n.aboutText),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () async {
            await launchUrl(
              Uri.parse(privacyUrl),
              mode: LaunchMode.externalApplication,
            );
          },
          child: Text(
            i18n.t(
              'Política de Privacidade',
              'Privacy Policy',
              'Política de Privacidad',
            ),
          ),
        ),
      ],
    );
  }


  void _changeLanguage() {
    showMenu<Locale>(
      context: context,
      position: const RelativeRect.fromLTRB(1000, 80, 12, 0),
      items: const [
        PopupMenuItem(value: Locale('pt'), child: Text('Português')),
        PopupMenuItem(value: Locale('en'), child: Text('English')),
        PopupMenuItem(value: Locale('es'), child: Text('Español')),
      ],
    ).then((loc) {
      if (loc == null) return;
      widget.onChangeLocale?.call(loc);
      setState(() {}); // refaz textos
    });
  }

  void _start() {
    final form = SessionForm(
      name: _nameCtrl.text.trim(),
      sector: _sectorCtrl.text.trim(),
      id: _idCtrl.text.trim(),
      total: 20,
      timeLimitSec: 10,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TriageScreen(
          form: form,
          onToggleTheme: widget.onToggleTheme ?? () {},
          onChangeLocale: widget.onChangeLocale ?? (_) {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18n(Localizations.localeOf(context));
    return Scaffold(
      appBar: AppBar(
        title: const Text('STARTRESCUE 2.0', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        actions: [
          IconButton(
            tooltip: i18n.flowchart,
            onPressed: _showFlowchart,
            icon: const Icon(Icons.account_tree_outlined),
          ),
          PopupMenuButton<Locale>(
            tooltip: i18n.language,
            icon: const Icon(Icons.language),
            onSelected: (loc) {
              _updateDefaultTexts(loc);
              widget.onChangeLocale?.call(loc);
              setState(() {});
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('pt'), child: Text('Português')),
              PopupMenuItem(value: Locale('en'), child: Text('English')),
              PopupMenuItem(value: Locale('es'), child: Text('Español')),
            ],
          ),
          IconButton(
            tooltip: i18n.light,
            onPressed: widget.onToggleTheme ?? () {},
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          IconButton(
            tooltip: i18n.aboutTitle,
            onPressed: _showAbout,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            final hero = Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF081525), Color(0xFF102D46)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset('assets/images/rescue_hero.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF142D49), Color(0xFF321B32)])),
                          child: const Center(child: Icon(Icons.emergency_outlined, size: 84, color: Color(0xFF67E8F9))),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('EMERGENCY TRAINING PLATFORM',
                    style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11, letterSpacing: 1.5)),
                  const SizedBox(height: 12),
                  Text(i18n.t('Cada decisão importa.', 'Every decision matters.', 'Cada decisión importa.'),
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, height: 1.12)),
                  const SizedBox(height: 16),
                  Text(i18n.t('Pratique a triagem START em cenários simulados de emergência.',
                    'Practice START triage in simulated emergency scenarios.',
                    'Practica el triaje START en escenarios simulados de emergencia.'),
                    style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 16, height: 1.5)),
                  const SizedBox(height: 24),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    _metric('20', i18n.t('Casos', 'Cases', 'Casos')),
                    _metric('10 s', i18n.t('Por caso', 'Per case', 'Por caso')),
                    _metric('START', i18n.t('Método', 'Method', 'Método')),
                  ]),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF237B9E))),
                    onPressed: _showFlowchart,
                    icon: const Icon(Icons.account_tree_outlined),
                    label: Text(i18n.flowchart),
                  ),
                ],
              ),
            );
            final form = Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(i18n.t('Nova sessão', 'New session', 'Nueva sesión'),
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(i18n.homeSubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: i18n.nameLabel, prefixIcon: const Icon(Icons.person_outline)), textInputAction: TextInputAction.next),
                  const SizedBox(height: 16),
                  TextField(controller: _sectorCtrl, decoration: InputDecoration(labelText: i18n.sectorLabel, prefixIcon: const Icon(Icons.groups_outlined)), textInputAction: TextInputAction.next),
                  const SizedBox(height: 16),
                  TextField(controller: _idCtrl, decoration: InputDecoration(labelText: i18n.idLabel, prefixIcon: const Icon(Icons.badge_outlined)), textInputAction: TextInputAction.done),
                  const SizedBox(height: 24),
                  FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0891B2), foregroundColor: Colors.white, minimumSize: const Size(0, 56)), onPressed: _start, icon: const Icon(Icons.play_arrow_rounded), label: Text(i18n.startBtn(20))),
                  const SizedBox(height: 16),
                  Text(i18n.t('Uso educacional. Não substitui protocolos institucionais.',
                    'Educational use. Does not replace institutional protocols.',
                    'Uso educativo. No sustituye protocolos institucionales.'),
                    style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                ],
              ),
            );
            return SingleChildScrollView(
              padding: EdgeInsets.all(constraints.maxWidth >= 900 ? 32 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1440),
                  child: constraints.maxWidth >= 900
                    ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(flex: 6, child: hero),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: form),
                      ])
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        hero, const SizedBox(height: 20), form,
                      ]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _metric(String value, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF17354D),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12)),
    ]),
  );
}
