# RoleUISync 0.4.1 — Carbonite és teljes WA-pozíciómentés

KARAKTERELRENDEZÉS ÉS ROLEUISYNC
A Tools and maintenance / Eszközök és karbantartás oldalon a Source character listából realm.karakter szerint válassz forrást, majd Import window layout. A megerősítés után reload történik. Ez ablak-, lista- és eszköztárelrendezést másol külön táblákba; quest, taxi, node, social és támadóhistory nem kerül át. Későbbi mozgatás nem módosítja a forráskarakter mentését.

RUIS-követőnél a kézi Carbonite importot a következő RUIS alkalmazás felülírhatja. Tartós etalonhoz a közös forrás karakteren/talenten készíts mentést. A Carbonite positions és Carbonite Revisited settings modul COMMON módban a common source etalonját használja. Hiányzó snapshot esetén a státusz most megnevezi a hiányzó modult; nem állít teljes visszaállítást. A punk kapcsolók, limit, TTL, figyelmeztetés és HUD-méret is átvihető. A valódi támadólista és személyes történet helyi marad.

Mortoize → Khamadore tank példa: Mortoize 1. talentjén a RUIS áttekintésében oldd fel a Tank/DPS etalont. A /ruis wa save all az ÖSSZES WA geometriáját menti és publikálja; az előző csoportkijelölést nem törli. Ez explicit master-művelet, nem automatikus mentés, és zárolt etalonnál megáll. Ezután /ruis capture menti a többi modult, köztük a Carbonite-ot. /reload vagy kijelentkezés írja lemezre. Khamadore tank talentjén /ruis apply, majd ha kéri, /reload. A WA triggerek, scriptek és load szabályok nem változnak. Új import eltérő UID-jaihoz a külön /ruis wa restore használható, a szigorú automatikus UID-egyezés megmarad.

## English

CHARACTER LAYOUTS AND ROLEUISYNC
In Tools and maintenance, choose a realm.character in Source character, then use Import window layout. Confirmation reloads the UI. Window/list/toolbar layouts are deep-copied; quest, taxi, node, social and attacker history are not transferred. Later movement does not change the source character layout.

For a RUIS follower, the next RUIS apply may replace a manual Carbonite import. Capture persistent templates on the configured common source character and talent. Carbonite positions and Carbonite Revisited settings in COMMON mode use the common-source template. Missing snapshots are now listed in status rather than reported as a complete restore. Punk flags, limits, TTL, warnings and HUD dimensions are supported; actual attacker history and personal data stay local.

Mortoize to Khamadore tank example: on Mortoize talent 1, unlock the Tank/DPS template in the RUIS overview. /ruis wa save all explicitly saves and publishes ALL WA geometry while retaining the old root selections. This is a master action, not automatic capture; a locked template blocks it. Then /ruis capture saves the remaining modules, including Carbonite. Reload or log out to persist. On Khamadore tank, /ruis apply, followed by reload when requested. WA triggers, scripts and load rules are unchanged. For new imports with changed UIDs, use the separate /ruis wa restore; automatic synchronization retains strict UID matching.
