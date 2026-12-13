import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'risk.dart' as risk;

const navy = Color(0xff082858),
    blue = Color(0xff0065cb),
    cyan = Color(0xff64e3ff),
    muted = Color(0xff546881),
    red = Color(0xffae3724),
    green = Color(0xff007861);
void main() => runApp(const Shield());

class Shield extends StatelessWidget {
  const Shield({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
      scaffoldBackgroundColor: const Color(0xfff2f6fb),
      fontFamily: 'Roboto',
    ),
    home: const Checkout(),
  );
}

class Checkout extends StatefulWidget {
  const Checkout({super.key});
  @override
  State<Checkout> createState() => _CheckoutState();
}

enum StepId { pay, warning, done, draft }

class _CheckoutState extends State<Checkout> {
  final amount = TextEditingController(text: '12500');
  final speech = FlutterTts();
  bool consent = false,
      call = true,
      share = false,
      link = false,
      fresh = true,
      hindi = false,
      failed = false;
  StepId step = StepId.pay;
  int get value => int.tryParse(amount.text) ?? 0;
  String get money =>
      '₹${value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d\d)*\d{3}$)'), (m) => '${m[1]},')}';
  String get name => fresh ? 'Aman Sharma' : 'Neha Rao';
  String get vpa => fresh ? 'aman42@demo' : 'neha@demo';
  risk.Pattern get pattern => risk.classify(
    value,
    fresh,
    consent && call,
    consent && share,
    consent && link,
  );
  List<String> get signals => [
    if (fresh) 'First payment to $name',
    if (value > 2000) 'Amount above ₹2,000',
    if (consent && call) 'Unknown caller on the line',
    if (consent && share) 'Screen sharing active',
    if (consent && link) 'Suspicious payment link',
  ];
  String get title => [
    'Payment review',
    'Possible impersonation',
    'Remote access risk',
    'Possible fake buyer',
  ][pattern.index];
  String get message => (hindi
      ? [
          '',
          'कॉलर अधिकारी बनकर पैसे माँग सकता है। कॉल काटें और पहचान की जाँच करें।',
          'स्क्रीन साझा करना बंद करें। कोई आपका पिन देख सकता है।',
          'पैसे पाने के लिए पिन नहीं चाहिए। यह पैसे भेजने का अनुरोध है।',
        ]
      : [
          '',
          'Someone may be posing as an official to pressure you. Hang up and verify their identity independently.',
          'Someone could see your PIN. Stop sharing your screen before you pay.',
          'This request sends money. You do not need to enter a PIN to receive a payment.',
        ])[pattern.index];
  String get packet =>
      '''DEMO • ${failed ? 'Failed debit' : 'Suspected fraud'}
Reference: DEMO-48291
Recipient: $name
UPI ID: $vpa
Amount: $money
Status: ${failed ? 'Debited, recipient unpaid' : 'Transfer completed'}
${failed ? 'Please trace this debit and check reversal status.' : 'Please investigate this transfer.\nReview: $title\nSignals: ${signals.join(', ')}'}
Generated locally • No report filed''';
  void go(StepId s) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (step == StepId.warning) stopVoice();
    setState(() => step = s);
  }

  void toast(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
  Future<void> stopVoice() async {
    try {
      await speech.stop();
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<void> listen() async {
    try {
      if (await speech.setLanguage(hindi ? 'hi-IN' : 'en-IN') != 1 ||
          await speech.speak(message) != 1) {
        if (mounted) toast('Voice unavailable on this device');
      }
    } catch (_) {
      if (mounted) toast('Voice unavailable on this device');
    }
  }

  Widget txt(
    String s, [
    double size = 15,
    Color color = navy,
    FontWeight weight = FontWeight.w500,
  ]) => Text(
    s,
    style: TextStyle(
      fontSize: size,
      height: 1.34,
      color: color,
      fontWeight: weight,
    ),
  );
  Widget gap([double h = 16]) => SizedBox(height: h);
  Widget card(List<Widget> children, [Color color = Colors.white]) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
  Widget action(String label, VoidCallback? fn, [bool primary = true]) =>
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: fn,
          style: FilledButton.styleFrom(
            backgroundColor: primary ? blue : Colors.white,
            foregroundColor: primary ? Colors.white : blue,
            minimumSize: const Size(0, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
  Widget toggle(
    IconData icon,
    String label,
    bool on,
    ValueChanged<bool> change,
  ) => Row(
    children: [
      Icon(icon, color: muted, size: 21),
      const SizedBox(width: 12),
      Expanded(child: txt(label)),
      Switch(value: on, onChanged: (v) => setState(() => change(v))),
    ],
  );
  List<Widget> pay() => [
    card([
      Row(
        children: [
          CircleAvatar(
            backgroundColor: cyan,
            child: txt(fresh ? 'AS' : 'NR', 16, navy, FontWeight.bold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                txt(name, 18, Colors.white, FontWeight.bold),
                txt(vpa, 14, cyan),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => fresh = !fresh),
            child: txt('Switch', 14, Colors.white),
          ),
        ],
      ),
      gap(),
      txt(
        fresh ? 'NEW RECIPIENT' : 'SAVED RECIPIENT',
        11,
        cyan,
        FontWeight.bold,
      ),
      TextField(
        controller: amount,
        onChanged: (_) => setState(() {}),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(7),
        ],
        cursorColor: cyan,
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        decoration: const InputDecoration(
          prefixText: '₹ ',
          prefixStyle: TextStyle(color: cyan, fontSize: 36),
          border: InputBorder.none,
          hintText: '0',
          hintStyle: TextStyle(color: Colors.white54),
        ),
      ),
    ], navy),
    gap(22),
    txt('Shield settings', 19, navy, FontWeight.bold),
    gap(10),
    card([
      toggle(
        Icons.shield_outlined,
        'Use device signals',
        consent,
        (v) => consent = v,
      ),
      txt(
        'Allow simulated call, sharing and link checks on this device. Turn off anytime.',
        13,
        muted,
      ),
      if (consent) ...[
        const Divider(height: 24),
        toggle(
          Icons.phone_in_talk_outlined,
          'Unknown call',
          call,
          (v) => call = v,
        ),
        toggle(
          Icons.screen_share_outlined,
          'Screen sharing',
          share,
          (v) => share = v,
        ),
        toggle(Icons.link, 'Suspicious link', link, (v) => link = v),
      ],
    ]),
    gap(),
    toggle(
      Icons.receipt_long_outlined,
      'Simulate failed debit',
      failed,
      (v) => failed = v,
    ),
    gap(),
    action(
      'Review $money',
      value == 0
          ? null
          : () => go(
              pattern == risk.Pattern.routine ? StepId.done : StepId.warning,
            ),
    ),
    gap(12),
    Center(child: txt('Demo only • No PIN or real money', 13, muted)),
  ];
  List<Widget> warning() => [
    card([
      const Icon(Icons.gpp_maybe_rounded, size: 48, color: red),
      gap(10),
      txt(title, 24, red, FontWeight.bold),
      gap(8),
      txt('$money to $name', 17),
      gap(),
      txt(message, 16),
      gap(8),
      Wrap(
        children: [
          TextButton.icon(
            onPressed: listen,
            icon: const Icon(Icons.volume_up_outlined),
            label: const Text('Listen'),
          ),
          TextButton(
            onPressed: () {
              stopVoice();
              setState(() => hindi = !hindi);
            },
            child: Text(hindi ? 'English' : 'Hindi'),
          ),
        ],
      ),
    ], const Color(0xffffeee6)),
    gap(),
    card([
      txt('Why Shield paused', 17, navy, FontWeight.bold),
      for (final s in signals) ...[
        gap(12),
        Row(
          children: [
            const Icon(Icons.info_outline, color: red, size: 18),
            const SizedBox(width: 10),
            Expanded(child: txt(s)),
          ],
        ),
      ],
    ]),
    gap(22),
    action('Cancel payment', () {
      go(StepId.pay);
      toast('Payment cancelled • No money sent');
    }),
    gap(10),
    action('Continue demo anyway', () => go(StepId.done), false),
  ];
  List<Widget> done() => [
    card([
      Icon(
        failed ? Icons.error_outline : Icons.check_circle,
        size: 56,
        color: failed ? red : green,
      ),
      gap(),
      txt(
        failed ? 'Debit failed to settle' : 'Demo payment sent',
        23,
        navy,
        FontWeight.bold,
      ),
      gap(8),
      txt(money, 36, navy, FontWeight.bold),
      txt('$name • $vpa'),
      gap(),
      txt('DEMO-48291', 13, muted),
      if (failed) ...[
        gap(),
        txt(
          'Your demo balance was debited but the recipient was not credited.',
          15,
          red,
        ),
      ],
    ]),
    gap(),
    card([
      txt(
        failed ? 'Track the debit' : 'Suspect fraud?',
        19,
        navy,
        FontWeight.bold,
      ),
      gap(8),
      txt(
        'Prepare a summary for review. Nothing will be submitted automatically.',
        15,
        muted,
      ),
      gap(),
      action(
        failed ? 'Prepare debit dispute' : 'Prepare fraud report',
        () => go(StepId.draft),
      ),
    ]),
    gap(),
    action('New payment', reset, false),
  ];
  void reset() {
    amount.text = '12500';
    fresh = true;
    failed = false;
    call = true;
    share = link = false;
    go(StepId.pay);
  }

  List<Widget> draft() => [
    txt('Dispute draft', 26, navy, FontWeight.bold),
    gap(),
    card([txt(packet, 16)]),
    gap(),
    txt(
      failed ? 'Review the details with your bank or payment provider.' : 'For a real incident, replace demo details with the actual transaction record before contacting your bank.',
      15,
      muted,
    ),
    gap(),
    action('Copy draft', () async {
      await Clipboard.setData(ClipboardData(text: packet));
      if (mounted) toast('Draft copied');
    }),
    gap(),
    action('New payment', reset, false),
  ];
  @override
  void dispose() {
    amount.dispose();
    stopVoice();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: step == StepId.pay,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) go(step == StepId.draft ? StepId.done : StepId.pay);
    },
    child: Scaffold(
      body: SafeArea(
        child: ListView(
          key: ValueKey(step),
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: blue, size: 29),
                const SizedBox(width: 8),
                Expanded(child: txt('Paytm Shield', 21, navy, FontWeight.w800)),
                txt('UPI DEMO', 12, blue, FontWeight.bold),
              ],
            ),
            gap(24),
            ...switch (step) {
              StepId.pay => pay(),
              StepId.warning => warning(),
              StepId.done => done(),
              StepId.draft => draft(),
            },
          ],
        ),
      ),
    ),
  );
}
