# Paytm Shield AI

A Flutter mobile prototype for Android and iOS by concept team **Paisa Vasul**. Try a simulated UPI checkout, see why a payment was paused before PIN entry, and prepare a dispute summary.

[Read the original one-page proposal](docs/Paytm_Shield_AI_One_Page.pdf)

**Team Paisa Vasul** — Yogish Reddy Dwarampudi, Bobby Nandigam, and Yaswanth Gudluru

## Walk through a suspected scam

| 1 · Configure checkout | 2 · Review the warning | 3 · Prepare a report |
|---|---|---|
| <img src="docs/screens/signals.png" width="260" alt="New recipient with unknown call enabled"> | <img src="docs/screens/warning.png" width="260" alt="Impersonation warning and reasons"> | <img src="docs/screens/draft.png" width="260" alt="Draft fraud report"> |

1. On the [initial screen](docs/screens/checkout.png), leave ₹12,500 and Aman Sharma selected. Enable **Use device signals**. The simulated unknown call is on by default. Tap **Review ₹12,500**.
2. Read the reasons, switch the advice to **Hindi**, or tap **Listen** for device speech. **Cancel payment** returns to checkout.
3. To explore recovery, choose **Continue demo anyway** → [demo receipt](docs/screens/receipt.png) → **Prepare fraud report**. **Copy draft** puts the text on the system clipboard. Nothing is filed.

## Try other cases

| Scenario | Steps from checkout |
|---|---|
| Routine | Disable device signals, tap **Switch** for the saved recipient, enter 500 and review. |
| Remote access | Use the original recipient and amount. Enable device signals, turn off unknown call and enable only screen sharing. |
| Fake buyer | Repeat with only suspicious link enabled. |
| Failed debit | Disable device signals, enable **Simulate failed debit**, review and tap **Prepare debit dispute**. |

| Debit without credit | Reversal request |
|---|---|
| <img src="docs/screens/failed.png" width="260" alt="Failed debit receipt"> | <img src="docs/screens/debit.png" width="260" alt="Draft debit dispute"> |

## Run locally

Use Flutter (developed with 3.47.1), an Android SDK or Xcode on macOS, and a connected phone or running emulator. From this directory run

```sh
flutter pub get
flutter devices
flutter run
```

Choose the mobile target when prompted. Install English and Hindi speech voices on the device for audio. For checks run `flutter analyze` and `flutter test`.

## How it works

[Checkout and dispute logic](lib/main.dart) passes five yes/no features to a [Bernoulli naive Bayes classifier](lib/risk.dart). It compares four equally weighted scenarios using illustrative likelihoods. The amount threshold is strictly above ₹2,000. The app always considers amount and recipient history. Switching off consent excludes all three simulated device flags by passing false. Active screen sharing takes priority over competing warnings because the PIN could be visible. A routine result advances directly to a simulated receipt. Other results pause checkout and show the active signals. The draft uses the same payment state and a fixed demo reference.

The prototype reads no calls, screen content or clipboard. It keeps payment state in memory. Speech uses the configured OS engine. All names, payment addresses and outcomes are examples. There is no PIN input, money movement, trained fraud model, live Paytm integration or submission to NPCI or I4C. The paper’s pilot targets remain untested.

The screenshots are actual Flutter widget renders at 390 × 844 logical pixels from the headless Flutter engine. They omit OS chrome. The capture helper in `test/render.sh` targets the development Mac with Flutter at `~/flutter`. Hardware audio and clipboard behavior require separate device checks.
