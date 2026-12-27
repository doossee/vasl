# Invitations and sharing review

Issue [#59](https://github.com/doossee/vasl/issues/59) · Evidence checked 27 December 2026

This review records the invitation entry point observed in the reference Android build, what the publicly served mindful.so web bundle says about the invitation model, what could not be verified, and the networking and consent decisions the founder must make before any implementation. No entry was saved, no invitation was sent, and no recipient journey was exercised.

## Sources checked

| Source | What it establishes | Limits |
|---|---|---|
| Reference phone walkthrough, 27–28 December 2026 | Mindful 1.0.3 (12) on Android 13. Full evidence is in [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md); sanitised screenshots are on branch `evidence/70-reference-walkthrough`. The **New entry editor** contains an **Invite** section reading **“Save the entry first, then invite others to join.”** The **Inbox** and **Search** entries show **“Coming in a later update”**. Mindful requires **Sign in with Google**; Settings offers server `mindful.so` (selected) or `mindful.uz`. | The Invite section is disabled until an entry is saved; no entry was saved, so no invitation dialog, recipient view, expiry or cancellation control was reachable on Android. |
| Mindful App Store listing, version 1.0.3 (checked 27 December 2026) | Description covers the prayer-anchored day planner, habits, balance stats, fasting and learning cards, and **“No password — sign in with your email in one tap”**. It makes **no invitation or sharing promise**; price $0, no in-app purchases. [App Store](https://apps.apple.com/za/app/mindful-so/id6787871842) | Marketing copy only. |
| Public mindful.so web bundle, `https://mindful.so/assets/index-BfWTDyMh.js` (checked 27 December 2026) | Contains the English/Uzbek strings and client code for the web collaboration model summarised below: page sharing, e-mail invitations for Gmail addresses, member roles, access levels, Inbox invitations with accept/dismiss, invite quotas, and an admin invite list with **Cancel invite**. [mindful.so](https://mindful.so) | The bundle is publicly served but the web UI was **not exercised** with a signed-in account; strings may cover admin/instance-owner tools rather than the ordinary phone flow. No parity with the Android 1.0.3 build is assumed. |

## Entry point and what the bundle describes

| Step | Evidence |
|---|---|
| **Entry point on Android** | New entry editor → **Invite** section, disabled with the copy *“Save the entry first, then invite others to join.”* Screenshots: `70-mindful-entry-editor.png`, `70-mindful-entry-editor-bottom.png`. Android **Inbox** is still a placeholder (`70-mindful-inbox.png`). |
| **Entry point in the web bundle** | **Share this page** → *“Invite people or publish to the web.”*; **Invite by email** with an *“Email addresses, separated by commas”* field (client splits on comma, semicolon or whitespace and checks an e-mail pattern). The invite request is sent for a page with a list of e-mails and an initial role (`edit`); the response returns updated access and the added e-mail list. |
| **Who can be invited** | Bundle strings: *“invites are for Gmail addresses (name@gmail.com)”*, *“enter an email address”*, *“Invited {emails}. They can sign in with Google.”* and *“Invited … joins on first Google sign-in”*. Recipients are identified by e-mail/Google sign-in; already-invited and already-joined addresses are rejected with dedicated messages (*“{name} is already invited”*, *“{name} is already in this Mind”*). |
| **Recipient experience** | Bundle strings: Inbox *“Mentions, comments and invitations arrive here.”*; a pending invitation row shows the inviter's e-mail with **accept** (`status: "accepted"`) and **dismiss** (`status: "dismissed"`) actions. A guest cannot invite people (*“guests can't invite people”*). The actual recipient screen was **not** seen or tested. |
| **Roles and access** | Roles: **Can edit**, **Can comment**, **Can view**, **Guest**; members screen copy *“People who can open the pages you share. Change what each person can do.”* Page general access options: **Only people invited**, **Everyone in the Mind**, **Anyone signed in with the link can view**; separate **Publish to the web** turns a page into a public website (*“anyone with the link can read”*). Statuses include *“Shared with {n} people”*, *“Only you have access”*, *“That page isn't shared with you”*, *“That page was moved to Trash or is no longer shared with you”*. |
| **Limits** | Bundle strings: *“You're the first one here, so this Mind is yours. You can invite people once you're in.”*, *“you've used all your invites”*, *“Thank you for bringing people into {brand}. You can now invite {n} in all.”*, *“{n} invited”*, *“invites||count”*. The exact quota number is server-driven and was not observed. |
| **Expiry and cancellation** | Invitation records carry a status (`pending`, `accepted`, `dismissed`). An admin-style invite list shows invitee e-mail, status and a **Cancel invite** action for pending rows (*“No invites yet.”*). **No invite-expiry string or rule was found** in the bundle, and no user-facing resend, cancel or revoke control for ordinary members was identified. None of these actions was exercised. |
| **Other bundle context** | Server-side model with Trash/Restore and an admin panel (*“Sign out everywhere”*, *“Suspend”*, *“Restore”*, *“Former member”*, *“Open their Mind”*). This confirms invitations are a server/account feature, not an offline one. |

## What is verified and what is not

- **Verified on Android:** the Invite section exists in the Mindful entry editor with the save-first gate; Inbox/Search are placeholders; Mindful requires Google sign-in and stores data against a selected server.
- **Not verified:** the invitation composer, what an invited recipient actually sees on phone or web, e-mail delivery, whether the invitation applies to one occurrence or the whole recurring series, invite expiry, cancellation/revocation, role changes, leaving/removal, or notifications. These were not exercised; the web bundle only describes the intended model.
- **Vasl today:** offline and on-device only, with no accounts, cloud, `INTERNET` permission or HTTP dependencies. There is no invitation or sharing implementation. The design keeps all data on the phone and sets accounts/cloud as v1 non-goals; only a founder-approved OpenSpec change may lift that non-goal.
- **Privacy sensitivity:** prayer times, tracker history, journals, reading and location are personal. An invitation for an activity must define exactly which fields leave the device; none of the prayer journal, location or private pages should be shareable implicitly.

## Unresolved decisions and recommended next action

1. **Networking and consent (primary decision).** Approve or reject moving any invitation data off the device. Invitations need a server, an invite delivery channel (e-mail or link), recipient identity and retention. If approved, a dedicated OpenSpec change must lift the no-account/cloud non-goal and define consent for both inviter and recipient before implementation.
2. **Scope of what is shared.** Decide whether invitations cover one activity occurrence, a recurring series (and how exceptions are handled), or a whole shared plan; one-to-one or group; and which fields are visible (title, category, prayer anchor, time, duration — never prayer history, location or journals by default).
3. **Identity model.** Mindful limits invites to Gmail addresses and requires Google sign-in. Vasl has no accounts; decide whether Vasl would require an account (related to #41), use e-mail magic links, or only a link without recipient identity, and what identity the recipient needs to accept.
4. **Roles and permissions.** Decide whether recipients can only view or also edit/comment (Mindful has edit/comment/view/guest roles) and whether the inviter can change or remove access.
5. **Expiry, cancellation and leaving.** Set an expiry period, a resend/cancel/revoke flow, and what happens when the inviter deletes the activity, removes a member, or uninstalls. Mindful's bundle exposes accept/dismiss and an admin cancel invite, with no expiry rule found — this is not enough to copy.
6. **Abuse, safety and limits.** Define invite quotas (Mindful limits invites), blocking/reporting, how recipients opt in before any data is stored, and how personal e-mail addresses are stored and deleted.
7. **Public link sharing.** Mindful also supports signed-in link access and public **Publish to the web** pages. Public pages conflict with Vasl's privacy-first offline design; recommend keeping public link/publish out of scope even if private invitations are later approved.
8. **Offline behaviour and test plan.** Decide what an offline inviter/recipient sees; plan tests on two accounts plus an iPhone/macOS host for iOS behaviour (**then test** on this Windows/Android host).
9. **Privacy/account documents.** Any approved networking requires updated privacy policy, consent copy and deletion route (see #43).

**Recommended next action:** keep invitations and sharing out of scope for the current offline release. The founder should answer decision 1 first — whether Vasl will ever send invitation data off the device and under what consent. If yes, write an approved OpenSpec change covering identity, server/provider, shared fields, expiry/cancel/revoke, abuse controls and deletion, and schedule it only after accounts/consent decisions are made. If no, record the deferral and close out the draft as not planned.

## Evidence references

- Device walkthrough and coverage limits: [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md)
- Sanitised screenshots on `evidence/70-reference-walkthrough`: `70-mindful-entry-editor.png`, `70-mindful-entry-editor-bottom.png`, `70-mindful-inbox.png`, `70-mindful-search.png`, `70-mindful-sidebar.png` (redacted), `70-mindful-settings.png` (redacted), `70-mindful-launch-signin.png`
- Public sources: [Mindful App Store](https://apps.apple.com/za/app/mindful-so/id6787871842) · [mindful.so](https://mindful.so)
- Earlier 6 December audit: [`docs/planning/reference-app-backlog.md`](reference-app-backlog.md) (item 6.4; Coverage limits)
- Related reviews: [`privacy-account-feedback-review.md`](privacy-account-feedback-review.md) (#43), [`learning-cards-review.md`](learning-cards-review.md) (#40)
