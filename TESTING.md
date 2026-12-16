## Ace second-normalization correction (PerformanceS15)

`python -X utf8 -B Development/test_ace_defaults_freshness_work.py` checks five non-Elv adapters, in-place parent/namespace/wildcard defaults before native profile switching, second-copy sanitization, isolated first/second snapshots, no-op/forced refresh, and error identity/retry. These paths again use the full public stamp because callback-visible staged namespaces must include current defaults. Historical S6/S7 single-snapshot counts are superseded; capture(false), Elv guarded COW, and preference target preparation remain. The existing Omen/four-adapter suites now require two effective snapshot copies on apply and one on standalone stamp. RUIS_PREPARED_TEST_SOURCE and RUIS_TEST_ARCHIVE select reviewed source/runtime bytes. Full actual-library checks are separate local evidence; native StabilityMonitor time/heap/latency remains pending.

## Elv stamp preparation (PerformanceS8)

`python -X utf8 -B Development/test_elv_preparation_work.py` exercises the complete TOC and Elv adapter under Lua 5.1. `RUIS_TEST_ARCHIVE` selects exact installer runtime; `RUIS_PREPARED_TEST_SOURCE` selects isolated Adapters.lua and Display.lua for before/after/mutation checks. Both retention passes execute; only untouched normalized apply-owned profile branches are shared in the second stamp. Policy fields, namespaces and global remain copied. Cover local source priority, late mover registration/absence, custom and changed hooks, public hooks, root/live/default context, split/unsplit globals, style-default replay isolation, malformed inputs, rollback policies, native errors and reentry. Standalone stamp still copies fully. Native StabilityMonitor CPU/heap/latency acceptance remains separate; F03 wrapper preparation and second normalization are not removed.

## Additional Ace apply preparation (PerformanceS7)

`python -X utf8 -B Development/test_ace_preparation_work.py` verifies private/Skada/SUF/Merfin using actual Lua 5.1 adapter bodies. `RUIS_TEST_ARCHIVE` selects exact installer runtime; `RUIS_PREPARED_TEST_SOURCE` selects isolated before/after/mutation Adapters.lua. Cover single preparation, standalone stamp/input sanitization, root/live/default/child and hook fallback, remembered defaults/namespace clearing, private reload/engine binding, SUF/native callbacks, Skada combat filtering and data/db precedence, dualspec/switch errors, rollback/retry and reentry. Elv still runs both policy passes; its guarded copy-on-write path is covered by PerformanceS8. Full TOC/native AceDB checks and native StabilityMonitor time/heap/latency remain distinct evidence.

## Omen apply preparation regression (PerformanceS6)

`python -X utf8 -B Development/test_omen_preparation_work.py` runs actual Lua 5.1 adapter and complete TOC/transaction tests. `RUIS_TEST_ARCHIVE` selects exact installer runtime; `RUIS_PREPARED_TEST_SOURCE` selects an isolated Adapters.lua for before/after and mutation checks. Verify one prepared copy, standalone stamp isolation/defaults, original public hooks, changed root/live/default/child contexts, reference identity, namespace cleanup, dualspec/profile/callback ordering, errors, reentry and complete transaction rollback/retry. Custom Elv mover hooks retain the conservative path; other reviewed Ace adapters are covered separately. Native StabilityMonitor CPU/latency/heap acceptance is separate.

## WA cycle traversal RC10

`python -X utf8 -B Development/test_wa_cycle_work.py`; RUIS_TEST_ARCHIVE selects actual installer bytes. Four methods check512aura stack work/cleanup/trigger identity/refresh order, cyclic/proposed/ambiguous/unresolved/self anchors,128/129depth and empty plan, error identity/fresh apply/reentry/forced refresh. Native timing and raid/DC acceptance separate.

## Owned global projection RC9

`python -X utf8 -B Development/test_global_capture_work.py` runs3 portable actual-runtime methods; `RUIS_TEST_ARCHIVE` selects immutable installer bytes. Split/unsplit work and independence, caller stamp ownership, late defaults, cyclic/unsupported scalar sanitization. Native time/render/combat/raid remain separate.

## Discarded Ace apply projection RC8

Run `python -X utf8 -B Development/test_ace_apply_work.py`; `RUIS_TEST_ARCHIVE` selects immutable installer bytes. Seven methods assert actual copying work and preserve six-kind refresh/namespace/default/global/switch/dualspec behavior, callback order/error identity, public capture overrides, complete capture/rollback and caller ownership. Fixture boundaries are explicit; native frame/render/combat/raid acceptance is separate.

## Capture and geometry work regression RC7

Run `python -X utf8 -B Development/test_capture_work.py` and `python -X utf8 -B Development/test_geometry_work.py`. Both accept `RUIS_TEST_ARCHIVE` for immutable installer runtime. Fourteen methods cover six Ace kinds, defaults/namespaces/global policies, independent copies, sanitizing fallback, getter order, primitive values, duplicate fields, cycles, structural equality, native error identity and apply/rollback. Fixtures use explicit controlled Ace/native objects; no private data is published. Native speed, protected combat behavior and raid acceptance remain separate.

# Testing

Python 3.13 and the Lupa Lua 5.1 backend are used for portable checks.

```text
python -m pip install -r requirements-ci.txt
python Development/publication.py dependencies
python Development/publication.py ci
```

CI checks explicit publication inputs, installer roots, original-client TOCs, XML closure, Lua 5.1 syntax, deterministic/immutable archives and the behavioral commands declared in release-manifest.json. Cross-addon inputs are pinned by commit. Dependencies are checked out beside this repository under their canonical addon names.

Historical/native suites may additionally need the original WotLK ElvUI/FrameXML, old archives or private external data; these inputs are not bundled. Native UI cursor/render, protected combat behavior, cold login and raid/FPS acceptance remain separate checks. The publication workflow does not claim these from mocks.

The locale-preference suite reuses `test_collection_preferences.py` and the three pinned, public addon test dependencies in `release-manifest.json`. Run `python Development/publication.py dependencies` before CI in a fresh checkout. These are test fixtures, not additional required runtime dependencies.

Local performance RC: `python -B -m unittest discover -s Development -p test_lazy_documentation.py` proves cold metadata-only help, ten-language content and package failure/combat states. Additional behavior suites are listed in release-manifest.json. No native render/FPS/taint/server acceptance is inferred.

## Required interoperability regressions and independent releases

`python Development/regression.py` runs affected installer-to-installer contracts first, then this product's declared regressions. `publication.py ci` uses the same runner before packaging. `--integration-only` runs only the affected integration baseline. Missing/failed/skipped/empty checks block; successful evidence is bound to the exact candidate addon/ZIP, selected peers and architecture. The publisher validates it before release-service access.

Compatibility depends on API/capability/data contracts, never equality of addon release labels. `integration-lock.json` hashes are reproducible test inputs, not runtime version requirements. Each release tests its own affected routes against the reviewed peer installers; unrelated addons are not fetched or required to pass their separate product regressions. Producers and consumers can be developed/released independently while incompatible protocol/schema changes still fail. The candidate's own root/dependency/SavedVariables scopes must match `integration-architecture.json`; historical peer TOCs need not equal a newer architecture snapshot.

`python Development/release_integration.py --all-contracts` audits the complete16-product reference cohort. `--cohort map.json` audits16 explicit local candidate ZIPs. Complete audits do not certify a single-addon release. External Cell changes are tested with the actual scoped source in their repair report; unrelated own releases do not depend on Cell release labels.

All16 own products and their internal modules/storage/communication/absence decisions are documented in the maintained `D:/WotLK/Addons/_Knowledge/ADDON_ARCHITECTURE.md` and the checked-in machine architecture. Changed contracts require updates to the affected product's contract snapshot, the canonical architecture and actual producer/consumer, partner absence and recovery tests. Explicit RUIS presentation adapters and MRC private paladin hand-back remain the only documented task takeovers; no implicit foreign SavedVariables writes.

Shared InspectData snapshots/metrics reach GRM without a second inspect or foreign native talent read. Fresh GUID/class/snapshot identity, complete/reliable active talents, inactive tuple preservation, stable gear, combat/native permissions/opt-in/note ACK still apply. Ready Check's response window is mandatory even with legacy settings. RaidFails packs use payload ABI1 plus full catalog validation, not matching RC numbers. Native raid/UI/font/caret/combat/taint/server ACK/FPS/Swatter acceptance remains separate from offline PASS.

MRC preference chain: `python -X utf8 -B Development/test_preference_chain_work.py` loads full native MRC and RUIS TOCs. Uses the separate SHA-verified stable installer in Development/preference-chain-peer.json by default (cached/fetched by the maintained integration downloader); `MRC_PREFERENCE_PEER_ARCHIVE` selects an explicit reviewed installer, `RUIS_TEST_ARCHIVE` exact RUIS ZIP, `RUIS_CHAIN_TEST_SOURCE` isolated per-file overrides. Proves target-only preparation, fresh capture/guards, override fallback, reentry/error/rollback and transient graph release. Native CPU/heap/latency acceptance remains separate; existing Core RUIS.apply.raidcooldowns phase measures the candidate without replacing its public hook.

The preference-chain legacy case reads the MRC Git tree pinned in ci_dependencies with git archive, without checkout/index writes, and proves operation without that older peer’s locale API. No runtime release label matching is required.

Full preference target preparation: `python -X utf8 -B Development/test_multi_preference_work.py` covers eight additional eligible chains and explicit no-preparation RaidFails/InspectData/VisualPlan routes. The fixture uses full RUIS, the existing pinned native MRC/RaidFails/Auctions core modules, and explicit data-backed store/locale/refresh boundaries for other owners; it is not native rendering. `test_preference_freshness_work.py` proves why availability/before capture and Elv second normalization stay fresh. Existing exact ZIP selector applies. Native CPU/heap/latency acceptance remains separate.

Required compiler compatibility: the exact installer payload and inline XML scripts are checked by both pinned Lupa Lua 5.1 and LuaJIT 2.1 backends. Missing backends fail validation. Every LuaJIT function has a separate GC/numeric constant budget of 32768. Run `python -B -m unittest discover -s Development -p test_lua_compat.py` for the focused publisher regression. Native acceptance on both game clients remains separate.

## 0.4.25-RC1 development candidate

Optional private binary-safe buffer for RUI1 text; same limits/checksum, no Graph1 or transaction change.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.
