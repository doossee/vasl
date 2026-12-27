# Supporter features review

Issue [#42](https://github.com/doossee/vasl/issues/42) · Evidence checked 27 December 2026

This review inventories Pillars Premium and personalization surfaces separately from Mindful's appearance settings, then records what Vasl already has and the product decisions needed before any commercial work is scheduled. No purchase, restore, paywall, alternate app icon or supporter screen was reachable on the reference Android phone.

## Sources checked

| Source | What it establishes | Limits |
|---|---|---|
| Reference phone walkthrough, 27–28 December 2026 | Pillars 3.0.20 (194) and Mindful 1.0.3 (12) on Android 13. Full screen evidence is in [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md); sanitised screenshots are on branch `evidence/70-reference-walkthrough`. | Pillars Android Settings shows **Prayer Times, Notifications, Themes, Languages, Mosque Pilot (NEW), Other** and below **Privacy Centre, Newsletter, FAQs & Feedback, Our Mission, Privacy Policy, v3.0.20 [194]**. No Subscription, purchase, restore, Premium, alternate icon or supporter entry. **Themes** offers only **Auto / Day Mode / Night Mode**. Mindful Android Settings shows **Account, Prayer times, Appearance (Light/Dark/Sepia/Midnight/Match my device), Accent colour (Blue/Orange/Teal/Purple/Pink/Gray), Server (mindful.so / mindful.uz), Sign out** — no premium or purchase surface. |
| Pillars App Store listing (US storefront, checked 27 December 2026) | Free app with In-App Purchases. The description says **“Get Pillars Premium Subscription to unlock: More themes (e.g. Fajr theme), Apple Watch support, Supporter birds, Supporter app icon, Much more coming!”** In-App Purchases list: **Pillars Premium (Annual) $49.99**, **Premium (Monthly) $11.99**, **Premium (Annual) $59.99**, **Premium (Monthly) $11.99**, **Premium (Family) $87.90**, **Premium (Family) $104.99**. [App Store](https://apps.apple.com/us/app/pillars-prayer-times-qibla/id1559086853) | Marketing copy and store price list only; the store page does not show what a supporter bird is or what the purchase/restore screens look like. Duplicate Annual/Monthly entries suggest more than one tier or offer, unverified. The UK storefront lists £39.99/£47.99 annual, £9.99 monthly and £83.99/£69.99 family. |
| Pillars FAQ, Premium & Billing (checked 27 December 2026) | **Free:** prayer times, mosque timetables, Qibla, notifications, prayer and fasting trackers, main widget; no ads, no account. **Premium:** optional **iPhone** subscription adding Apple Watch app, Full Athan, Fajr Smart Alarm, PrayFirst app blocking, more widgets, weather themes, Sunnah and White Day fast tracking. **“Premium isn't yet available on Android”** where core features are free. Cancel in-app at **Settings > Subscription > Cancel subscription**; Apple handles refunds; website supporters manage that subscription separately. Premium is linked to the **Apple Account** because Pillars has no accounts; after reinstall, tap **Restore** on the last onboarding screen (reinstalling removes tracker history). [FAQs](https://thepillarsapp.com/faqs#premium-billing) | Describes the iPhone product. None of those iPhone Premium screens (Subscription settings, paywall, purchase, Restore, Watch, alarm or supporter cosmetics) could be verified on this Windows/Android host — **then test** on an iPhone/macOS host. FAQ also notes a **“Support Pillars”** website link (Stripe). |
| Pillars terms (checked 27 December 2026) | Subscriptions auto-renew until cancelled; **3-day free trial** for new users; all purchases non-refundable, cancel through the App Store or Google Play; prices may change with notice. [Terms](https://thepillarsapp.com/terms) | Standard legal copy; not validated against an active purchase. |
| Mindful App Store and Google Play listings, plus mindful.so web bundle (checked 27 December 2026) | App Store offer is **$0** with **`hasInAppPurchases: false`**; Google Play lists no in-app purchases and no ads; the mindful.so bundle contains appearance/accent/server and page-trash **Restore** strings, but no premium, supporter, purchase or subscription tier. [App Store](https://apps.apple.com/za/app/mindful-so/id6787871842) · [Google Play](https://play.google.com/store/apps/details?id=com.mindful.so) · [mindful.so](https://mindful.so) | No supporter model observed in Mindful; its **Restore** strings refer to pages and account recovery, not purchases. |

## Premium boundaries observed or published

| Area | Pillars free | Pillars Premium (published) | Observed on Android reference |
|---|---|---|---|
| Prayer times, Qibla, notifications, trackers, main widget | Yes | — | All present and free in Pillars 3.0.20; no lock or upsell was shown. |
| Themes | **Auto / Day / Night** | More themes including **Fajr theme** and **weather themes** | Only the three free modes appear in **Themes**; no paid theme or lock. |
| Widgets | Main widget | More widgets | Home-screen widget registered by the installed package; not placed on the launcher (see #42 observation). |
| Full Athan | Free on Android | Premium on iPhone (AlarmKit, iOS 26.1+) | Athan selection exists on Android; iPhone behaviour is **then test**. |
| Fajr Smart Alarm / PrayFirst / Apple Watch / Tracker Live Activity | — | Premium iPhone features | Not reachable on Android; **then test**. |
| Fasting extras | Core tracker and fasting ledger | **Sunnah and White Day fast tracking** | Tracker and fasting ledger visible; no premium fast types shown. |
| Personalization | Basic themes | **Supporter birds**, **supporter app icon** | Neither is visible or explained anywhere on Android; no alternate icon chooser. |
| Account / restore | No account | Purchase tied to Apple Account; **Restore** on last onboarding screen | No account, sign-in, restore or subscription row in Android Settings. |

## Personalization inventory

| Surface | Pillars 3.0.20 Android | Mindful 1.0.3 Android / web | Vasl today |
|---|---|---|---|
| Theme | Auto, Day Mode, Night Mode | Appearance: Light, Dark, Sepia, Midnight, Match my device | System, Light, Dark (draft 9.1; implemented in **Settings**) |
| Accent / colour | None observed | Accent colour: Blue, Orange, Teal, Purple, Pink, Gray | None (fixed token palette) |
| App icon | No chooser observed; **supporter app icon** only in store copy | None | Single launcher icon; no alternate icons |
| Languages | Device plus English, Türkçe, العربية, Français, Deutsch, Español, Italiano, Nederlands, Bahasa Indonesia | Store listing says English; release note says Uzbek added; in-app device language not exposed on Android build | Uzbek (Latin, Cyrillic), Russian, English + system |
| Server / sync choice | None (no accounts) | mindful.so / mindful.uz server selector | None — offline, on-device only |
| Supporter recognition | **Supporter birds** / **supporter app icon** named in store copy | None found | None |

## Original Vasl design and constraints

- The approved [app design](../superpowers/specs/2026-11-23-vasl-app-design.md) lists **ads and paid features** and **paid themes and icons** as **v1 non-goals**, together with accounts/cloud and Apple Watch. Only an approved OpenSpec change may lift a non-goal for that feature; #42 therefore starts as a review, not implementation.
- **Worship stays free.** The design's anti-goals include *“anything related to worship requires payment”* and *“the user's location leaves the phone”*. Prayer times, reminders, Qibla, tracking and zikr must never be gated.
- The design keeps all data on the phone and has **no account or cloud**. [SPEC](../SPEC.md) §7 says the revenue model (one-time purchase or subscription for extra features) is **not decided**, and the architecture must allow adding a subscription later without rework.
- Current Settings exposes only theme mode (system/light/dark), language and prayer city. There is no accent colour, extra theme, alternate icon, supporter badge, purchase, restore or subscription code in the app.
- Mindful provides no supporter or commercial reference to follow; Pillars' commercial model is iPhone-only and tied to the Apple Account, which conflicts with Vasl's no-account/offline default unless explicitly approved.

## Unresolved decisions and recommended next action

1. **Revenue model.** Decide whether Vasl will ever charge (optional supporter one-time purchase, subscription, donation link, or none). If a subscription is considered, decide trial, family plan, regional pricing for Uzbekistan, and whether Android-first Google Play billing is supported from day one (Pillars Premium is iPhone-only today).
2. **Free boundary.** Confirm in writing what is free forever (all worship, prayer times, reminders, Qibla, trackers, zikr, main widget and core themes) and what, if anything, might be an optional cosmetic extra (extra themes, accent colours, alternate app icon, supporter recognition). Do not schedule any gated worship feature.
3. **Restore without accounts.** Vasl has no accounts or cloud. If purchases are ever added, decide whether restoration is purely through the platform store account (Apple/Google) or another mechanism, and how it behaves offline and after reinstall without reintroducing accounts.
4. **Supporter birds and supporter app icon.** Their meaning, look and behaviour are not documented in public sources or observable on Android. Obtain an iPhone/Pillars Premium build or founder-approved Vasl-original designs before treating them as requirements; do not copy the name or artwork blindly.
5. **iPhone-only Premium surfaces — then test.** Purchase, Restore, Settings > Subscription cancel, paywall/copy, weather/Fajr themes, supporter birds/icon, Full Athan, Fajr Smart Alarm, PrayFirst, Live Activity and Watch all require an iPhone/macOS host and remain unverified here.
6. **Mindful.** No purchase, restore, premium or supporter surface exists in the observed build/listings; no action from Mindful.
7. **Legal and store readiness.** Terms, refunds, trial and renewal copy, store fees and tax for Uzbekistan are not prepared; keep out of v1 until a model is chosen.

**Recommended next action:** keep supporter features and paid personalization out of scope for the current release. The founder should decide decisions 1–4; if a supporter tier is approved, write a dedicated OpenSpec change limited to approved cosmetic extras with store-managed restore and an iPhone/Android purchase-and-restore test plan, while keeping every worship feature free.

## Evidence references

- Device walkthrough and coverage limits: [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md)
- Sanitised screenshots on `evidence/70-reference-walkthrough`: `70-pillars-settings.png`, `70-pillars-settings-bottom.png`, `70-pillars-settings-themes.png`, `70-mindful-settings.png` (redacted)
- Earlier 6 December audit: [`docs/planning/reference-app-backlog.md`](reference-app-backlog.md) (Learning and personal preferences, item 8.3; Coverage limits)
- Design constraints: [`docs/superpowers/specs/2026-11-23-vasl-app-design.md`](../superpowers/specs/2026-11-23-vasl-app-design.md), [`docs/SPEC.md`](../SPEC.md) §7
