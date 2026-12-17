## 0.4.27-RC1 - 2026-12-17

- Adapt EC navigation and topic pages to ElvUI 7; retain setting owners and operational controls.
- Reviewed core: 2026.12.17-Mortoize-RC4; capability-based fallback. Native acceptance pending.

## 0.4.26-RC1

ElvUI7 cohort adapters and compatibility documentation. Ingame acceptance pending.

## 0.4.24-RC2 - 2026-12-14

Adds mandatory Lua 5.1 and LuaJIT 2.1 compiler checks for installer Lua and inline XML scripts, with separate per-function constant budgets and required compiler backends. Existing gameplay behavior, data ownership and runtime compatibility contracts are preserved. This release carries the accepted compatibility task's build safeguards; no new native raid/server or quantitative performance acceptance is claimed.

## 0.4.24-RC1 - 2026-12-11

Reduces repeated capture/checksum/geometry and own preference preparation work. Guarded ElvUI copy-on-write and explicit fallback retain native callback order, mutable Ace defaults and rollback behavior. RC release of the previously installed performance candidate PerformanceS15_20261210_1. The user reports a game test without errors. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.4.23 - 2026-12-09

Stable release of the latest maintained 0.4.22-RC12 candidate, with audited documentation and installer metadata. Original-WotLK APIs, storage ownership, protocols and optional capability contracts are preserved; addon release labels may differ. Required interoperability and product regressions are rerun for this release. Native server/raid/render acceptance is documented separately.

## 0.4.22-RC12 (local candidate)

Unified product display colors in configuration, runtime headings and addon labels; preserve original names, locales and profile fonts.

Validation: portable Lua 5.1 and product CI; native-client rendering remains separate.

## 0.4.22-RC11 — 2026-12-09 (local RC)

Hungarian terminology and help corrections; preserve English WoW terms and multilingual aliases. Bound addon-owned button captions without changing the profile font. Existing gameplay/data/protocol contracts remain unchanged. Offline checks and native-client acceptance are separate.

## 0.4.22-RC10 - local unpublished WA cycle-stack reuse

Avoid per-aura empty traversal tables in WA geometry apply. Preserve identity, cycle/depth guards, errors/reentry, trigger ownership and parent-first refresh. No user aura/WA/DBM business code, schema, scheduling, network or GC policy change.

## 0.4.22-RC9 — local unpublished owned-global fix

- Avoid a second deep copy of already-owned global projections.
- Keep direct stamp caller isolation, default expansion and style defaults.
- Add3 portable regressions; no WA/DBM/geometry/GC/network/scheduler changes.

## 0.4.22-RC8 — local unpublished discarded-copy fix

- Avoid the unused current.profile deep copy/default expansion in six generic Ace apply paths.
- Preserve full rollback capture, native profile callbacks, custom capture overrides and input isolation.
- Seven portable actual-runtime methods; old RC7 negative and four valid one-change mutants rejected.
- No aura, persistence schema, scheduling, network or GC policy changes.

## 0.4.22-RC7 — local unpublished work optimization

- Reuse already-owned Ace capture output, preserving unusual-metadata sanitization.
- Avoid primitive copy calls and identity-equal deep-comparison calls in geometry helpers.
- Add14 portable actual-runtime regression methods; no user aura/trigger/SV schema changes.
- Native performance and raid acceptance remain pending.

## 0.4.22-RC6 - 2026-12-07 (local, unpublished)



Cold startup retains help chapter metadata; complete help bodies load on first read from an optional addon. All ten languages, saved choices, search and EC help remain supported. Message tables instantiate only on first access per locale. Keep all installer folders together.

## 0.4.22-RC3 — local locale display fix

## 0.4.22-RC5 — 2026-12-07

README and visual identity RC for original WoW 3.3.5a.

- Product-specific gold/blue logo and wordmark, with light/dark artwork and local PNG/SVG assets.
- Centered README header with live CI, prerelease version, client, language, issue and support badges.
- Short features and quick start, direct installer links, ten-language manual navigation and collapsible folder/developer details.
- Existing original screenshots, accepted emblems and upstream credits are retained. The complete logo assets accompany the installable documentation.

This is an RC prerelease. This revision changes documentation, artwork and release-version metadata; gameplay behavior, saved-data schemas and integration ownership are unchanged. Existing localization and searchable EC help are retained. No additional native-client acceptance or live installation is claimed.


## 0.4.22-RC4 — 2026-12-07

Documentation and localization RC for original WoW 3.3.5a.

- Ten selectable UI/help languages: enUS, deDE, frFR, esES, esMX, ruRU, koKR, zhCN, zhTW and huHU; enGB uses enUS. New installations follow the client language and manual choices persist.
- Complete Markdown manuals and chapter-based help inside the native ElvUI /ec tree, with a language selector and cross-chapter search.
- Language names follow the selected UI language and include stable locale codes. This avoids foreign-script-only labels in the selector.
- Addon identities remain unchanged in every language. Hungarian retains English WoW names and established game terminology.
- Buy Me a Coffee support link in the documentation and generated in-game guide: https://buymeacoffee.com/mortoize.
- Existing character/guild data, native client locale, user font settings and integration ownership are preserved. No new automatic financial action is introduced.

This remains an RC prerelease. Additional language catalogs contain machine translation and welcome native-speaker review. Asian-language content requires appropriate font coverage; readable language labels alone do not provide CJK/Hangul glyphs. Native renderer/combat/server acceptance is separate from offline CI. Close WoW, back up your own SavedVariables, install every addon folder from the ZIP, and restart the entire client. Do not copy someone else's WTF files.


Language names follow the selected UI language and include ASCII locale IDs. Addon names and colored version headers retain their original English identity in every locale. No font/profile, GetLocale, protocol or SavedVariables change.

## 0.4.22-RC2 — local documentation packaging

Bundle all public root Markdown referenced by the manual. Repository source/license links remain usable from the installer. Previous unpublished candidate archives are retained. Runtime behavior is unchanged.

# Changelog

## 0.4.22-RC1 — local, unpublished

- Added all original WotLK client locales plus Hungarian, automatic client matching and manual selection.
- Added complete multilingual Markdown guides and EC chapter/search readers.
- Kept native data, player text, original dependencies and English WoW terminology in Hungarian.
- Offline verification and local packages only; no GitHub publication or live deployment.

## 0.4.21-RC2 — 2026-12-06

Publication packaging release: documented source, explicit installer manifest, component notices, portable regression checks and automatic prereleases. Existing gameplay behavior and saved-data ownership are preserved.

## 0.4.19-RC1 — 2026-12-04

Sync action bar keys in the active native global or character binding set without changing its selection or writing the inactive store. Add General keybindings, default Common, with independent Own/Common/Role selection. Capture registered movement, targeting, bags, chat and UI commands, including available addon bindings; direct spell/macro, pet/stance and arbitrary CLICK commands remain outside this portable module.

Both modules share one conflict-checked transaction and native save. Contradictory assignments fail before adapter writes. Missing target providers are skipped without clearing their keys. Empty lists remove bindings; an absent legacy module preserves local general keys. Read-only template preparation, explicit capture, compact storage, transfer validation, rollback, combat and editor guards are preserved.

After installing, unlock and capture on the configured source to publish the new general block; apply on followers. EC Save and Save own UI do not publish templates. Global mode intentionally updates the account-wide binding content while keeping the native checkbox unchanged. Existing action templates need no new capture for the scope fix.

Verification: `python -B -m unittest test_general_bindings test_binding_scope test_binding_removal`; full source/archive and saved-data evidence in `Development/Keybindings_0419_20261204`. Offline checks; no automatic installation or WTF writes.

Earlier entries below are historical.

## 0.4.18-RC2.2 — 2026-12-04

Honor the native global keybinding choice. Automatic/manual RUIS sync leaves active account-wide keys and both disk stores untouched, despite old own snapshots, ROLE/COMMON/OFF, login or talent changes. Character-key sync requires native Character Specific Keybindings to be enabled. RUIS Common selects a template source and does not change native scope. Transaction rollback restores its captured set directly. Global masters can still publish templates. No snapshot migration or new capture is needed.

Validation: `python -B -m unittest test_binding_scope test_binding_removal` from Development; native ElvUI checkbox body, independent account/character stores, fresh VM and rollback. Release evidence: `Development/BindingScope_20261204/REPORT_HU.md`. Offline verification; no automatic deployment or WTF changes.

## 0.4.18-RC2.1 — 2026-12-04

Fix removed/rebound action keys returning from stale own-state keymaps. Restore only displaced unrelated commands or commands omitted by legacy snapshots. Raise gold section edges above parent backdrops on every reuse. Respect active WA anchor modes and native self-reference fallback; dormant frame references cannot block geometry. Existing templates remain usable; no new capture or SavedVariables migration. Close the client to install, restart, then `/ruis apply` on a follower.

All 29 saved module groups are audited through current source and the release payload. Private saved replay and remaining missing WA anchors are documented in `Development/LoadAudit_20261204/REPORT_HU.md`. Offline verification; no automatic deployment or WTF changes.

## 0.4.15 beta — 2026-11-30

## 0.4.18-RC2 — 2026-12-03

Optional Viper preferencesV4; MRH display/activation/mover ownership, private-state exclusion and native-operation guards. Package: `RoleUISync_v0.4.18_RC2.zip`. Validation and release proof: `_Knowledge/RC2Repairs_20261203/REPORT_HU.md` in the canonical collection. This RC2 package is not automatically deployed. Earlier dated reports below retain their original scope.

## 0.4.17-RC1 — 2026-11-30

RC1 promotion after the user reported successful client testing of 0.4.16. New patch version and package; runtime behavior unchanged. Version identifiers and current release documentation updated. No live deployment; previous versioned archives preserved.

Cover released Raid Cooldowns beta93 preferences: Healer Mana warnings and native threshold endpoints; per-key Own/Other notification channels; explicitly requested AutoInvite password, channels and eligibility/rank/level/cap filters; help language, RL summary geometry, Buff Watch visibility, Raid Tools migration and eighth Operations mover. Separate optional raidPreferencesV2 preserves older templates and rollback. Respect native password validation, critical<low, header dragging and active invitation guards; never start invitations while applying preferences. Validate original 0.4.14 failures and real beta93 code through logout/reload, transfer, two talents, modes, native readers and rollback. Raid/personal/runtime data retain ownership. Addon-only ZIP remains enforced; MRC source and WTF are not modified.

## 0.4.14 — 2026-11-30

Strip the Interface/AddOns wrapper; package RoleUISync directly at ZIP root. Current build.py delegates to the maintained validated packager. Exclude historical test reports from the installable payload. Runtime behavior, dependency/SavedVariables contracts and user data are unchanged.

## 0.4.13 beta — 2026-11-30

Save current Carbonite dock/Favorites language, PlayerAlias display toggles, GRM personal display/reminders, GuildDKP language/launcher/bid-strip width, DeathRollMate settlement geometry, GearLens tooltip presentation and compact Healer Mana preferences. Keep private operational data and permissions with their owners. Accept actual current mana-list dimensions; old bounds blocked complete capture. A separate optional generation preserves legacy templates and transaction rollback. Validate original-archive failure, real logout handler, fresh-VM reload, transfer, both talents, modes, guards and absent-root rollback; offline only.

# Changelog

## 0.4.12 beta — 2026-11-29

- Enumerated installed addons through the original indexed API. Hid absent providers and the retired Visual Plan import stub; recognized integrated Carbonite positions in Revisited and distinguished disabled from unloaded.
- Fixed old own-layout activation replay while addon synchronization is OFF, including explicit recovery; filtered activation by installed managed names and protected required dependencies. Legacy-addon migration only disables a present enabled predecessor.
- Added current MRC/Auctions/GuildDKP/GearLens/Carbonite display preferences and 22 native mover positions, per-view Social sizes and Raid Fails review dimensions. Generic ElvUI application preserves per-addon mover ownership. Personal filters, data, plans and financial state remain excluded.
- Added named gold sections and persistent blue/native-caret input focus with pooled lifecycle restoration.
- Verified 11 new scenarios, native skins, save/follower/transfer/rollback, ownership and idle work. Current WA/Carbonite/GearLens regression passes 105 checks; two original-Carbonite checks are explicitly skipped because that obsolete client addon is absent. Live-client validation pending.

## 0.4.11 beta — 2026-11-28

- Stopped treating DataStore core names and addon profile keys as owned characters. Personal Characters snapshots, local RUIS use and explicit manual registration supply ownership evidence.
- Applied the same filtered registry to rows, own-character count and master dropdown; kept unverified legacy records stored and recoverable through manual registration or later local login.
- Preserved existing role assignments, layouts, recovery points and configured sources. Ownership survives local compact storage and is excluded from template transfer.
- Reproduced the 0.4.10 defect and verified nine ownership/UI scenarios. A read-only replay of local saved data shows 65 names reduced to 12 own characters, 53 unverified records retained and no missing personal snapshots. Live verification pending.

## 0.4.10 beta — 2026-11-28

- Applied GRM's blue/gold Mortoize title, gold section headings, dark panels, alternating rows and persistent blue selection.
- Used native ElvUI panel/control skins and profile font size/style, including the fork's Highlight text fallback; preserved standalone operation.
- Separated the overlapping Save own UI and Reload UI actions.
- Verified the four pages, dialogs, pooled controls, original installed ElvUI skin/font bodies and GRM style parity offline. Save/restore and source-capture regressions pass; live rendering pending.

## 0.4.9 beta — 2026-11-25

- Added common, role and local preferences for Raid Fails, DeathRollMate, GRM, GuildDKP display, InspectData, PlayerAlias, GearLens help language and Visual Plan popups.
- Extended Raid Cooldowns to the boss panel, Auctions to workshop preferences and Carbonite Revisited to current gathering options.
- Added Lua 5.1 regression coverage for source capture, follower apply, recovery, transfer, rollback, legacy templates and character-local data.

## 2026-11-24 — Development source migration

- Established the GitHub-ready source repository from the current `0.4.8` working tree.
- Added repository documentation, Git ignore/attribute rules and editor defaults.
- Preserved runtime source bytes, assets, original release notes and existing attribution.
- No addon release or runtime change was made by this migration.

Earlier release history remains in the original documentation under `Source/`.

## 2026-11-24 — Tests included

Moved existing development tests and helpers beside Source, retained compatibility paths, documented prerequisites and excluded large local-only research inputs from Git.

## 0.4.16 — 2026-11-30

Collection audit repairs and install-only runtime packaging. Data ownership and prior archives preserved; see the collection repair report for exact behavior and verification.

## Additional release context moved from the README

## Local 0.4.22-RC10 WA cycle-stack work (unpublished)

Reuse one apply-local traversal stack after each completed cycle check. UID/anchor matching, proposed-cycle and128level defenses, trigger ownership, geometry output, refresh ordering and rollback stay unchanged. Current2222own-aura replay keeps2156matches/66existinganchor skips/zerochanges while traversal tables fall2156to1. This is allocation evidence, not native FPS proof.

## Local 0.4.22-RC9 global capture optimization (unpublished)

Reuse an already-owned sanitized global projection during capture/effective normalization. Direct caller stamp still copies, with fresh defaults and independent output. No user aura/DBM/scheduling/schema change. Native speed and raid acceptance remain separate.

## Local 0.4.22-RC8 Ace apply optimization (unpublished)

Internal apply comparison no longer clones/default-expands a current.profile that it never reads. Namespaces/global remain fresh, full public capture and transaction rollback are unchanged, and replaced capture hooks still run. Native speed and raid acceptance remain pending.

## Local 0.4.22-RC7 capture work optimization (unpublished)

Already-owned Ace captures avoid a second deep copy, with the original sanitizing path for unusual metadata. Geometry selection and patching avoid helper calls for scalar/identical values. Profiles, defaults, isolated snapshots, protected WA positions and rollback stay supported. Native performance acceptance is pending.

## 0.4.25-RC1 development candidate

Optional private binary-safe buffer for RUI1 text; same limits/checksum, no Graph1 or transaction change.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.


## 0.4.25-RC2

Accepted first-pass Lua 5.1/LuaJIT behavior is unchanged. Refresh installer download links and accepted-state release metadata; previous immutable RC package is retained.
