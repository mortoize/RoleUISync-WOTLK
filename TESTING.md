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
