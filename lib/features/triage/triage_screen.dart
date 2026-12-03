
import 'package:flutter/material.dart';

import 'models.dart';
import 'triage_controller.dart';
import 'results_screen.dart';

class TriageScreen extends StatefulWidget {
final SessionForm form;
final VoidCallback onToggleTheme;
final ValueChanged<Locale> onChangeLocale;

const TriageScreen({
super.key,
required this.form,
required this.onToggleTheme,
required this.onChangeLocale,
});

@override
State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
TriageController? _ctrl;

@override
void didChangeDependencies() {
super.didChangeDependencies();
final loc = Localizations.localeOf(context);

final i18n = I18n(loc);

if (_ctrl == null) {
_ctrl = TriageController(i18n, widget.form);
_ctrl!.startTimer(() {
if (mounted && !_finishing) setState(() {});
}, _onTimeUp);
} else {
_ctrl!.setLocale(loc);
}
}

@override
void dispose() {
_ctrl?.stopTimer();
super.dispose();
}

bool _finishing = false;

void _onTimeUp() {
if (!mounted || _finishing) return;
_goNext();
}

void _goNext() {
if (!mounted || _finishing) return;

final ctrl = _ctrl!;
if (ctrl.index >= ctrl.cases.length) return;

final hasMore = ctrl.next();
if (!hasMore) {
_finishing = true;
ctrl.stopTimer();

final i18n = I18n(Localizations.localeOf(context));
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (_) => ResultsScreen(
form: widget.form,
i18n: i18n,
rows: List.of(ctrl.answers),
),
),
);
return;
}

setState(() {});
ctrl.startTimer(
() {
if (mounted && !_finishing) setState(() {});
},
_onTimeUp,
);
}

ButtonStyle _interventionStyle(bool completed, {bool hemorrhage = false}) => OutlinedButton.styleFrom(
  minimumSize: const Size(double.infinity, 60),
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  backgroundColor: completed ? const Color(0xFF164E63) : hemorrhage ? const Color(0xFF35131D) : const Color(0xFF101E35),
  foregroundColor: hemorrhage ? const Color(0xFFFCA5A5) : const Color(0xFF67E8F9),
  side: BorderSide(color: hemorrhage ? const Color(0xFFEF4444) : const Color(0xFF22D3EE), width: 1.5),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
);

void _tryAnswer(TriageColor color) {
final i18n = I18n(Localizations.localeOf(context));
final ctrl = _ctrl!;
if (_finishing || ctrl.index >= ctrl.cases.length) return;
final c = ctrl.cases[ctrl.index];

// Exige controle de hemorragia exsanguinante.
if (c.hemExs && !ctrl.tourniquet) {
ScaffoldMessenger.of(context).removeCurrentSnackBar();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(i18n.mustApplyTourniquet),
duration: const Duration(seconds: 1),
),
);
return;
}

// Exige abertura das vias aéreas quando não há respiração inicial.
if (!c.respIni && !ctrl.airwayOpened) {
ScaffoldMessenger.of(context).removeCurrentSnackBar();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
i18n.t(
'Abra as vias aéreas antes de classificar a vítima.',
'Open the airway before classifying the victim.',
'Abra la vía aérea antes de clasificar a la víctima.',
),
),
duration: const Duration(seconds: 1),
),
);
return;
}

setState(() => ctrl.answer(color));
}


@override
Widget build(BuildContext context) {
final i18n = I18n(Localizations.localeOf(context));
final ctrl = _ctrl!;
final c = ctrl.cases[ctrl.index];
final page = ctrl.pageLabel;
final rule = ctrl.currentRule();

return Scaffold(
appBar: AppBar(
title: const Text('STARTRESCUE 2.0'),
leading: IconButton(
icon: const Icon(Icons.arrow_back),
onPressed: () => Navigator.of(context).maybePop(),
),
actions: [
IconButton(
tooltip: i18n.light,
onPressed: widget.onToggleTheme,
icon: const Icon(Icons.brightness_6_outlined),
),
PopupMenuButton<Locale>(
tooltip: i18n.language,
icon: const Icon(Icons.language),
onSelected: (loc) {
widget.onChangeLocale(loc);
_ctrl!.setLocale(loc);
setState(() {});
},
itemBuilder: (_) => const [
PopupMenuItem(value: Locale('pt'), child: Text('Português')),
PopupMenuItem(value: Locale('en'), child: Text('English')),
PopupMenuItem(value: Locale('es'), child: Text('Español')),
],
),

],
),
body: SafeArea(
child: Padding(
padding: const EdgeInsets.all(10),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [Color(0xFF101E35), Color(0xFF23335B)]),
borderRadius: BorderRadius.circular(18),
),
child: Column(children: [
Row(children: [
const Icon(Icons.monitor_heart_outlined, color: Color(0xFF67E8F9)),
const SizedBox(width: 8),
Expanded(child: Text('${i18n.caseTitle} • $page', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
Text('${ctrl.secondsLeft}s', style: TextStyle(color: ctrl.secondsLeft <= 3 ? const Color(0xFFFCA5A5) : const Color(0xFF67E8F9), fontSize: 30, fontWeight: FontWeight.bold)),
]),
const SizedBox(height: 12),
LinearProgressIndicator(value: (ctrl.secondsLeft / widget.form.timeLimitSec).clamp(0.0, 1.0).toDouble(), backgroundColor: const Color(0xFF334155), color: const Color(0xFF67E8F9)),
]),
),

if (ctrl.airwayOpened || ctrl.tourniquet) ...[
const SizedBox(height: 8),
Wrap(
spacing: 8,
children: [
if (ctrl.airwayOpened) Chip(label: Text(i18n.airwayOpenedMsg)),
if (ctrl.tourniquet) Chip(label: Text(i18n.tourniquetAppliedNowClassify)),
],
),
],
const SizedBox(height: 8),

Expanded(
child: SingleChildScrollView(
child: LayoutBuilder(builder: (context, constraints) {
final assessment = Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Text(i18n.t('Intervenções', 'Interventions', 'Intervenciones'), style: Theme.of(context).textTheme.titleMedium),
const SizedBox(height: 8),
Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
OutlinedButton.icon(
style: _interventionStyle(ctrl.tourniquet, hemorrhage: true),
onPressed: () {
final caseData = c;

if (!caseData.hemExs) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(i18n.noExsanguinatingHere),
duration: const Duration(seconds: 1),
),
);
return;
}

final applied = ctrl.applyTourniquet();
setState(() {});
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
applied
? i18n.tourniquetAppliedNowClassify
    : i18n.tourniquetAlreadyApplied,
),
duration: const Duration(seconds: 1),
),
);
},
icon: Icon(ctrl.tourniquet ? Icons.check_circle_outline : Icons.medical_services_outlined, size: 26),
label: Text(i18n.applyTourniquet),
),
const SizedBox(height: 10),
OutlinedButton.icon(
style: _interventionStyle(ctrl.airwayOpened),
onPressed: () {
setState(() => ctrl.openAirway());

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(i18n.airwayOpenedMsg),
duration: const Duration(seconds: 1),
),
);

},
icon: Icon(ctrl.airwayOpened ? Icons.check_circle_outline : Icons.air, size: 26),
label: Text(i18n.openAirway),
),
]),
const SizedBox(height: 12),
_CaseCard(i18n: i18n, data: c, airwayOpened: ctrl.airwayOpened),
const SizedBox(height: 12),


if (ctrl.selected != null) ...[
const SizedBox(height: 12),
Text(
'${i18n.correctAnswer}: '
'${rule.color == ctrl.selected ? '✓' : '✗'}  ${rule.explain}',
),
],
const SizedBox(height: 12),
],
);
final scene = _OperationalPanel(i18n: i18n);
if (constraints.maxWidth >= 850) {
return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
Expanded(flex: 4, child: scene),
const SizedBox(width: 16),
Expanded(flex: 6, child: assessment),
]);
}
return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
assessment,
const SizedBox(height: 12),
scene,
]);
}),
),
),

Text(i18n.t('Classificação START', 'START classification', 'Clasificación START'), style: Theme.of(context).textTheme.titleMedium),
const SizedBox(height: 8),
GridView.count(
crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 4 : 2,
mainAxisSpacing: 10,
crossAxisSpacing: 10,
mainAxisExtent: 60,
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
children: [
_ColorButton(color: TriageColor.green,  i18n: i18n, onTap: () => _tryAnswer(TriageColor.green)),
_ColorButton(color: TriageColor.yellow, i18n: i18n, onTap: () => _tryAnswer(TriageColor.yellow)),
_ColorButton(color: TriageColor.red,    i18n: i18n, onTap: () => _tryAnswer(TriageColor.red)),
_ColorButton(color: TriageColor.black,  i18n: i18n, onTap: () => _tryAnswer(TriageColor.black)),
],
),

const SizedBox(height: 8),
SafeArea(
top: false,
child: SizedBox(
height: 42,
child: ElevatedButton(
onPressed: _goNext,
style: ElevatedButton.styleFrom(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
),
child: Text(i18n.next),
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



class _CaseCard extends StatelessWidget {
final I18n i18n;
final CaseData data;
final bool airwayOpened;
const _CaseCard({required this.i18n, required this.data, required this.airwayOpened});

String _sex(Sex s) => s == Sex.male
? i18n.t('Masculino', 'Male', 'Masculino')
    : i18n.t('Feminino', 'Female', 'Femenino');

String _yn(bool v) => v ? i18n.yes : i18n.no;

String _frText() {
if (!data.respIni && !airwayOpened) return '00';
if (!data.respIni && airwayOpened && !data.respPos) return '00';
return '${data.fr}';
}

String _tecText() {
final absent = i18n.t('ausente', 'absent', 'ausente');
if (!data.respIni && !airwayOpened) return absent;
if (!data.respIni && airwayOpened && !data.respPos) return absent;
return data.tecSec.isInfinite ? '∞' : data.tecSec.toStringAsFixed(1);
}

bool _obedeceDisplay() {
if (!data.respIni) return false;
if (!data.respIni && airwayOpened && data.respPos) return false;
return data.obedece;
}

@override
Widget build(BuildContext context) {
return Card(
color: const Color(0xFF0A1929),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFF237B9E))),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(i18n.caseTitle, style: Theme.of(context).textTheme.titleLarge),
const SizedBox(height: 8),

_row(context, i18n.ageLabel, '${data.idade}   |   ${i18n.sexLabel}: ${_sex(data.sexo)}'),

if (data.sexo == Sex.female)
_row(context, i18n.pregnant, data.gestante),

if (data.idoso)
_row(context, i18n.elderly, i18n.yes),

_row(context, i18n.exsang, _yn(data.hemExs)),
_row(context, i18n.walk, _yn(data.deambula)),
_row(context, i18n.breathInit, _yn(data.respIni)),
if (!data.respIni && airwayOpened)
_row(context, i18n.breathAfter, _yn(data.respPos)),
const SizedBox(height: 12),
Row(children: [
Expanded(child: _vital('FR', _frText())),
const SizedBox(width: 10),
Expanded(child: _vital('TEC', _tecText())),
const SizedBox(width: 10),
Expanded(child: _vital(i18n.obeys, _yn(_obedeceDisplay()))),
]),
const SizedBox(height: 12),

_row(context, i18n.injuries, i18n.lesionToLocale(data.lesao)),
],
),
),
);
}

Widget _vital(String label, String value) => Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(color: const Color(0xFF101E35), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF237B9E))),
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(label, style: const TextStyle(color: Color(0xFFCBD5E1))),
FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 30, fontWeight: FontWeight.bold))),
]),
);

Widget _row(BuildContext context, String k, String v) =>
Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text('$k: $v'));
}

class _ColorButton extends StatelessWidget {
final TriageColor color;
final I18n i18n;
final VoidCallback onTap;
const _ColorButton({required this.color, required this.i18n, required this.onTap});

@override
Widget build(BuildContext context) {
return SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
onPressed: onTap,
style: ElevatedButton.styleFrom(
backgroundColor: color.color(),
foregroundColor: color.fg(),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
),
child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(color == TriageColor.green ? Icons.directions_walk : color == TriageColor.yellow ? Icons.airline_seat_flat : color == TriageColor.red ? Icons.medical_services : Icons.remove_circle_outline, size: 25), const SizedBox(height: 5), Text(color.label(i18n.lang), style: const TextStyle(fontWeight: FontWeight.bold))])),
),
);
}
}

class _OperationalPanel extends StatelessWidget {
  final I18n i18n;
  const _OperationalPanel({required this.i18n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF081525),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF237B9E)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(i18n.t('CENTRAL DE OPERAÇÕES', 'OPERATIONS CENTER', 'CENTRO DE OPERACIONES'),
          style: const TextStyle(color: Color(0xFF67E8F9), letterSpacing: 1.4, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/startrescue_cenario.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => CustomPaint(painter: _RescueScenePainter()))),
        ),
        const SizedBox(height: 16),
        Text(i18n.t('Ambiente de treinamento', 'Training environment', 'Entorno de entrenamiento'),
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(i18n.t('Ilustração ambiental. Utilize os dados clínicos para classificar a vítima.',
          'Environmental illustration. Use clinical data to classify the patient.',
          'Ilustración ambiental. Utilice los datos clínicos para clasificar a la víctima.'),
          style: const TextStyle(color: Color(0xFFCBD5E1))),
      ]),
    );
  }
}

class _RescueScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320, size.height / 200);
    final p = Paint();
    p.shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF06101F), Color(0xFF25445C)]).createShader(const Rect.fromLTWH(0, 0, 320, 200));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 320, 200), const Radius.circular(12)), p);
    p.shader = null;
    p.color = const Color(0xFF142333);
    canvas.drawPath(Path()..moveTo(0, 200)..lineTo(120, 95)..lineTo(200, 95)..lineTo(320, 200)..close(), p);
    p.color = const Color(0xFF52677C);
    p.strokeWidth = 2;
    for (var y = 110.0; y < 200; y += 20) {
      canvas.drawLine(Offset(160, y), Offset(160, y + 8), p);
    }
    for (final light in [const Offset(112, 70), const Offset(190, 70)]) {
      p.shader = RadialGradient(colors: [light.dx < 150 ? const Color(0xAAEF4444) : const Color(0xAA38BDF8), const Color(0x00000000)])
        .createShader(Rect.fromCircle(center: light, radius: 65));
      canvas.drawCircle(light, 65, p);
    }
    p.shader = null;
    p.color = const Color(0xFFCBD5E1);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(95, 78, 115, 65), const Radius.circular(8)), p);
    p.color = const Color(0xFF233B50);
    canvas.drawRect(const Rect.fromLTWH(102, 85, 45, 23), p);
    p.color = const Color(0xFFDC2626);
    canvas.drawRect(const Rect.fromLTWH(170, 94, 9, 30), p);
    canvas.drawRect(const Rect.fromLTWH(160, 104, 29, 9), p);
    p.color = const Color(0xFFEF4444);
    canvas.drawRect(const Rect.fromLTWH(102, 70, 28, 7), p);
    p.color = const Color(0xFF38BDF8);
    canvas.drawRect(const Rect.fromLTWH(178, 70, 28, 7), p);
    p.color = const Color(0xFF030712);
    canvas.drawCircle(const Offset(117, 143), 12, p);
    canvas.drawCircle(const Offset(188, 143), 12, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RescueScenePainter oldDelegate) => false;
}
