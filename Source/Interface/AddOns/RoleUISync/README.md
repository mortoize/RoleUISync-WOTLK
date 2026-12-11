<div align="center">

# Mortoize's Role UI Sync

[![CI](https://github.com/mortoize/RoleUISync-WOTLK/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mortoize/RoleUISync-WOTLK/actions/workflows/ci.yml) [![RC release](https://img.shields.io/github/v/release/mortoize/RoleUISync-WOTLK?include_prereleases&sort=semver&label=release&style=flat)](https://github.com/mortoize/RoleUISync-WOTLK/releases) [![Original WoW 3.3.5a](https://img.shields.io/badge/WoW-3.3.5a-d7b56d?style=flat)](#install-and-update) [![Ten languages](https://img.shields.io/badge/languages-10-76b8e7?style=flat)](#documentation-and-languages)

[![GitHub issues](https://img.shields.io/github/issues/mortoize/RoleUISync-WOTLK?style=flat)](https://github.com/mortoize/RoleUISync-WOTLK/issues) [![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-support-ffdd00?style=flat&logo=buymeacoffee&logoColor=000)](https://buymeacoffee.com/mortoize)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/branding/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/branding/logo-light.png">
  <img src="docs/branding/logo-light.png" alt="Mortoize&#x27;s Role UI Sync logo" width="720">
</picture>

**Keep role-specific UI templates, controlled profile transfers and recovery together.**

[Download](https://github.com/mortoize/RoleUISync-WOTLK/releases/download/v0.4.24-RC1/RoleUISync-WOTLK-0.4.24-RC1.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/mortoize/RoleUISync-WOTLK/issues) · [Support development](https://buymeacoffee.com/mortoize)

[Features](#features) · [Quick start](#quick-start) · [Install](#install-and-update) · [Languages](#documentation-and-languages) · [Help](#help-and-support)

</div>

## Features

- Save and restore role-specific UI templates.
- Keep a bounded history of earlier ETALON templates for recovery.
- Control which supported addon profiles participate in a transfer.
- Preserve character-local preferences and explicit recovery choices.
- Use the searchable, ten-language guide inside ElvUI when available.

## Quick start

1. Open `/ruis` and review the supported profile adapters.
2. Choose the role and template scope you want to manage.
3. Create an ETALON before applying a different template.

## Install and update

**Original World of Warcraft 3.3.5a · build 12340 · Interface 30300 · Lua 5.1.**

<!-- installer-download:start -->
**Download the installable RC ZIP:** [RoleUISync-WOTLK-0.4.24-RC1.zip](https://github.com/mortoize/RoleUISync-WOTLK/releases/download/v0.4.24-RC1/RoleUISync-WOTLK-0.4.24-RC1.zip)

Current candidate: **0.4.24-RC1** — RC prerelease. [Release notes and SHA256 checksums](https://github.com/mortoize/RoleUISync-WOTLK/releases/tag/v0.4.24-RC1). GitHub's automatic **Source code (zip)** archive is the development checkout.
<!-- installer-download:end -->

Close WoW completely, extract every addon folder from the ZIP directly into `Interface/AddOns`, enable the addon and its dependencies, then restart the entire client. Keep your own WTF/SavedVariables when updating.

No separate mandatory addon dependency. ElvUI is optional for the integrated help reader.

<details>
<summary>Included addon folders</summary>

- `RoleUISync`
- `RoleUISync_Documentation`

</details>

## Documentation and languages

[English](docs/enUS/README.md) · [Magyar](docs/huHU/README.md) · [Deutsch](docs/deDE/README.md) · [Français](docs/frFR/README.md) · [Español (España)](docs/esES/README.md) · [Español (Latinoamérica)](docs/esMX/README.md) · [Русский](docs/ruRU/README.md) · [한국어](docs/koKR/README.md) · [简体中文](docs/zhCN/README.md) · [繁體中文](docs/zhTW/README.md)

Read the [complete manual index](docs/README.md) for settings, examples and troubleshooting. Fresh installations follow the original client language; enGB uses enUS. A manual selection is saved. Hungarian keeps English WoW names and terminology. Additional language catalogs include machine translation; native-speaker review is welcome. CJK/Hangul content requires suitable in-game font coverage.

Open `/ec` → this addon → **Help** for the menu-based guide, language selector and search. Without ElvUI, the Markdown manual remains available; ElvUI is not required for the addon's main function.

## Integrations

Optional adapters cover ElvUI, WeakAuras and supported Mortoize addons. Availability depends on which addons are installed; a template does not make an unsupported profile portable.

## Help and support

[Report a reproducible issue](https://github.com/mortoize/RoleUISync-WOTLK/issues) with the addon version, steps and a focused Lua error. See [SUPPORT.md](SUPPORT.md) and [CONTRIBUTING.md](CONTRIBUTING.md) for reporting and translation contributions.

If the addons help you, [Buy Me a Coffee](https://buymeacoffee.com/mortoize) supports their development. Donations are optional.

<details>
<summary>For developers: source layout and validation</summary>

Runtime sources are in `Source/`; portable test/build helpers are in `Development/`. See [TESTING.md](TESTING.md), [CHANGELOG.md](CHANGELOG.md) and [the visual identity assets](docs/branding/README.md).

CI checks original Lua 5.1, the explicit TOC/XML/asset manifest and selected behavioral regressions. Its badge shows workflow status; native rendering, combat/taint and server/raid acceptance are separate checks.

</details>

## Credits and licenses

Original Mortoize code, publication tooling and new artwork use MIT. Inherited code, data, fonts, media and bundled libraries retain their own terms. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

<details>
<summary>Historical source documentation (earlier releases)</summary>

## 0.4.21-RC1 — 2026-12-06

Aktuális ETALON mellett szerepkörönként 1–5 korábbi, valóban megváltozott verzió (alap: 3). Nincs új tartós teljes karakter-backup. Az egyszeri migráció a Login/Talent change backupokat eltávolítja; a LOCAL állapot, master-kötések, WA-pozícióvédelem és korábbi kézi recovery pontok megmaradnak. Új Recovery választók; visszaállítás új ETALON-revíziót tesz közzé, az élő UI alkalmazása továbbra külön művelet. Import, Undo és védett WA-pozíciómentés is megőrzi az előző ETALON-t. Változatlan CVars/frame-pozíciók nem kérnek fölösleges refresh-t, a kényszerített refresh és UserPlaced-tulajdon megmarad. Opt-in adapterenkénti capture/apply mérés.

Offline release; not deployed. Detailed proof: `_Knowledge/PerformanceRepair_20261206`.

RoleUISync 0.4.20-RC1 — gyorsabb indulás, 2026-12-05

Belépéskor nem fut többé az összes karakter UI-mentésének kötelező újrainternelése.
A Graph1 betöltés eleve megőrzi a megosztott hivatkozásokat; az új capture továbbra
is helyesen ment, üres deduplikációs pool mellett is. A régi, nem-graph mentések
értékei is megmaradnak. Nincs új mentésformátum vagy szükséges új etalonrögzítés.
A kézi legacy tömörítés fejlesztői belépője megmarad, login nem hívja.

A mentés/visszaállítás, WA-geometria és védett recovery, Saját/Közös/Szerepkör,
valamint a global/character keybinding szabályai a korábbi kiadás szerint működnek.
Zárt kliensnél telepítsd az addonmappát, majd teljesen indítsd újra a játékot.
SavedVariables/WTF fájl nem törlendő. A 0.4.19-RC1 csomag visszaállítási pont marad.

Offline ellenőrzés és korlátok: _Knowledge/RaidStabilityFix_20261205/REPORT_HU.txt.
Ez az induláskori torlódás külön javítása; az ICC-hez tartozó LibGetFrame overlay
önálló csomag. A kész csomag nem jelent automatikus éles telepítést.

Korábbi kiadások:

RoleUISync 0.4.19-RC1 — action bar és általános keybindingek, 2026-12-04

A RUIS global és character módban is szinkronizálja az action bar billentyűit, a natív Character Specific Keybindings kapcsoló átállítása nélkül. Mindig az aktuálisan kiválasztott készletet menti; a másik készlet megmarad. A közös RUIS-forrás kiválasztása ettől független.

Új modul: Általános keybindingek / General keybindings, alapból Közös módban. A movement, targeting, táskák, térkép, chat és kezelőfelület natív kötései, továbbá az elérhető regisztrált addonparancsok szinkronizálhatók. Külön Saját/Közös/Szerepkör választás. A közvetlen SPELL/MACRO, pet/stance és idegen CLICK parancsok nem kerülnek automatikusan ebbe a hordozható modulba.

Az action bar és általános kiosztás egy ellenőrzött tranzakcióval, egyetlen natív mentéssel alkalmazódik. Az eltérő források azonos billentyűre adott, ellentmondó parancsai írás előtt látható hibát okoznak; ilyenkor igazítsd az etalonok kiosztását. Nem elérhető addonparancs kimarad, a helyi kötéseit nem törli. Az állapot a készletet, a kezelt modulokat és a kimaradó parancsok számát mutatja.

Frissítés és használat:
1. Zárt kliensnél másold a ZIP RoleUISync mappáját az Interface/AddOns alá, majd indítsd a játékot. A WTF/SavedVariables megőrzendő.
2. A feloldott közös masteren állítsd be és mentsd az EC/WoW keybindingokat, majd Etalon mentése / /ruis capture. Az általános modul új adatköre csak friss capture-rel kerül az etalonba. Szerepkör módban az érintett másik masteren is készíts capture-t.
3. A követőn /ruis apply. A global/character kapcsolót nem kell emiatt átállítani. Az EC Save és a Saját UI mentése önmagában nem frissíti a publikált etalont.

A régi action bar etalonok tovább használhatók. Hiányzó általános blokk nem töröl és nem állít vissza általános kötéseket. Nincs automatikus adattisztítás vagy etalonfeloldás. Global módban a választott kiosztás az account közös kiosztását frissíti. Combat és nyitott keybinder alatt az alkalmazás vár.

Offline Lua 5.1 ellenőrzés és kiadási bizonyíték: Development/Keybindings_0419_20261204. A csomag nem települ automatikusan; natív klienspróba még szükséges.

Korábbi kiadások (történeti leírások; az új működés a fenti):

RoleUISync 0.4.18-RC2.2 — 2026-12-04

A WoW/ElvUI natív global keybinding-választása elsőbbséget kap. Ha a Character Specific Keybindings nincs bekapcsolva, a RUIS nem tölti rá sem a saját karakteres mentést, sem a szerep- vagy közös etalon keybindingjait, és nem írja át egyik natív bindingkészletet sem. A többi UI-beállítás továbbra is szinkronizálható. Az állapotsor jelzi a global keybindingok megőrzését. Karakterenkénti keybindingszinkronhoz a natív Character Specific Keybindings kapcsoló bekapcsolása szükséges; a RUIS Common/Közös mód ettől külön a követett etalon forrását választja ki.

Ez a korábbi SaveBindings(2) kényszert javítja, amely alkalmazáskor újra bekapcsolta az egyéni kiosztást. A tranzakciós rollback a korábbi készletet közvetlenül állítja vissza. A master global módból is menthet etalont a karakterenkénti módot választó követőknek. A régi mentések érvényesek, új capture nem szükséges.

Telepítés: zárt kliensnél másold a ZIP RoleUISync mappáját az Interface/AddOns alá, indítsd újra a klienst, a keybinderben kapcsold ki a Character Specific Keybindings beállítást és ments. A /ruis apply, reload, új belépés és talentváltás ezután megtartja a global kiosztást. A csomag nem települ automatikusan. Részletek: Development/BindingScope_20261204/REPORT_HU.md a fejlesztői repositoryban.

Korábbi kiadások:

RoleUISync 0.4.18-RC2.1 — 2026-12-04

Javítva: a saját mentés régi action bar keybindingjai nem írhatják felül az etalonban törölt vagy áthelyezett kötéseket. Az arany szakaszkeret a panel háttere fölött marad, lapváltás és újrafelhasználás után is. WA Screen/UIParent és más, nem Select Frame módjánál a régi, inaktív anchor-hivatkozás nem blokkolja a geometria betöltését.

A meglévő #65 TANK/DPS etalon használható, új capture nem szükséges ehhez a javításhoz. Telepítsd a ZIP RoleUISync mappáját zárt kliensnél az Interface/AddOns alá, indítsd újra a klienst, Bailookon /ruis apply. A kézi /ruis save saját állapotot ment; a master etalont az Etalon mentése / /ruis capture frissíti, feloldott etalonnál. Az ElvUI keybinder Save gombja önmagában csak a WoW keybindingokat menti.

A 2026-12-04-es, csak olvasott mentésauditban 66 aura 10 ténylegesen hiányzó Select Frame anchorra hivatkozik; ezek geometriája biztonsági okból helyben marad. A részletes lista és a 29 paramétercsoport ellenőrzése: Development/LoadAudit_20261204/REPORT_HU.md a fejlesztői repositoryban. A WA trigger/script/load, karakterhelyi adatok és meglévő mentések megmaradnak. Offline ellenőrzés; élő klienspróba még szükséges. A csomag nem települ automatikusan.

Korábbi kiadási leírások:

RoleUISync 0.4.18-RC2 — 2026-12-03

Optional Viper preferencesV4; MRH display/activation/mover ownership, private-state exclusion and native-operation guards.
RC2 package; native client verification is separate. Previous dated notes follow.

# RoleUISync 0.4.17-RC1 — megjelenítés és védett mentések

A Raid Cooldowns beta100 megjelenítési beállításaihoz a boss summary gombja is menthető. A mana-warning, értesítési és AutoInvite beállítások, köztük a jelszó és szűrők továbbra is szinkronizálhatók. Aktív meghívási sor, raidterv, Premade/Visual Plan tartalom és karakteres adatok nem etalontartalmak. Az új mezőkhöz a feloldott etalonkarakteren/talenten új `/ruis capture` szükséges; Közös módban a kijelölt közös forráson. Követőn `/ruis apply`, majd a kért `/reload`. Saját mentés: `/ruis save`.

A frissítés új TOC-fájlt tölt: telepítés után először teljes kliensújraindítás szükséges. A `preferencesV3` külön opcionális generáció; régi sablon hiánya megőrzi a helyi új kapcsolókat. A GearLens három fő kapcsolója, valamint a Carbonite beta30 Spellbook hét preferenciája és két movere is kezelhető. A keresett szöveg, lap és Pet/secure állapot helyi marad. A RUIS saját ablakhelye karakterenként mentett.

A WA-horgonyok UID alapján követik az átnevezést. Szűrt csoportmentés a külső horgony minimális azonosságát is megőrzi; másik aura nem kapja meg a régi név miatt a hivatkozást. Nem feloldható vagy körkörös horgonynál az érintett geometria kimarad, az ok a naplóban látható. A protected WA checkpoint továbbra csak kifejezett mentéssel frissül.

Újonnan menthető:

- Healer Mana: warning főkapcsoló, csak harcban, külön low/critical kapcsoló és DBM-hang. A low 2–100 és critical 1–99 teljes natív tartomány elfogadott, critical mindig low alatt.
- Saját és mások értesítései: warning, hang, voice, timer bar, countdown és előjelzés; alap-, ability-, rule-, buff- és utility-bejegyzések.
- AutoInvite: pontos, kis/nagybetű-érzékeny jelszó, guild/whisper csatornák, guild/friends/anyone és rangszűrés, numerikus ranglista, minimumszint és maximális létszám. Az etalonexport az AutoInvite jelszavát is tartalmazza.
- Súgó nyelve, RL boss summary ablakhelyzete/skálája, Buff Watch elrejtett elemei és a Raid Tools migrációs jelzője.
- A Raid Operations nyolcadik natív mozgatója. Az általános ElvUI-profil sem írhatja felül a dedikált Saját/Közös/Szerepkör módját.

A régi mentésből hiányzó `raidPreferencesV2` blokk semleges az új mezőkre. Alkalmazás nem indít AutoInvite-ot vagy meghívást. Aktív AutoInvite/pending meghívás mellett a belépési feltételek nem módosulnak; harc, encounter, raidművelet és normál címsorhúzás alatt a módosítás vár. Régi szavak/kódok kompatibilitási mezői és a natív passwordVersion megmaradnak.

A raid-/premade-/Visual Plan tervek, kiosztások, előzmények, paladin kivételek és karakteres fogyóeszközválasztás az eredeti adatgazdánál maradnak. A futó meghívási sor, listener állapota, warning epizódok és más runtime-állapot nem lesznek etalonadatok.

Ellenőrzés: 16 célzott forgatókönyv az eredeti MRC beta93 ZIP natív Lua-kódjával; a korábbi RUIS 0.4.14 két hibájának reprodukciója, valós logout-handler, friss VM, második talent, export/import, módok, rollback, hiányzó provider, natív értesítési olvasók és műveleti guardok. A régi RUIS regressziók is futnak. Ez offline ellenőrzés; nem élő kliens-/hang-/secure-frame próba. A Raid Cooldowns forrása és a WTF nem módosult.


## Korábbi kiadások

# RoleUISync 0.4.14 beta — közvetlen telepítőcsomag

A ZIP gyökerében a RoleUISync mappa található. Ezt közvetlenül az Interface/AddOns alá másold; nincs további Interface/AddOns, Source vagy Development burkolómappa. A 0.4.13 beállításmentési javításai megmaradnak.

## Korábbi kiadások

# RoleUISync 0.4.13 beta — beállításmentési audit

A kimaradt új megjelenítési mezők és a mentést blokkoló Healer Mana méretvalidálás javítva. Részletes hatókör és használat: [PREFERENCE_COVERAGE_HU.md](PREFERENCE_COVERAGE_HU.md).

Az új mezők mentéséhez a feloldott etalonkarakteren/talenten `/ruis capture`, a követőn `/ruis apply`, majd a kért `/reload`. Saját karakter/talent mentése: `/ruis save`. A korábbi sablonok megmaradnak; az új mezők csak új capture után állnak rendelkezésre.

## Korábbi kiadások


# RoleUISync 0.4.12 beta – aktuális addonok, új panelek, címes keretek

A Modulok lapon csak a ténylegesen telepített szolgáltatók jelennek meg.
A kikapcsolt és a még be nem töltött addon megkülönböztethető. A régi Visual Plan
importshim nem önálló megjelenítési modul; az új Visual Plan a Raid Cooldowns része.
A Carbonite-pozíciókat a jelenlegi Revisited csomagban is felismeri.

Az Addonok ki- és bekapcsolása külön engedélyezendő. Kikapcsolt módban régi saját
mentésből vagy visszaállítási pontból sem változtat addonállapotot. Aktív szinkron
csak telepített addonra hat; megőrzi a RoleUISyncet, ElvUI-t és az engedélyezve maradó
addonok kötelező függőségeit. Hiányzó függőségű addont nem aktivál.

Új menthető megjelenítések:

- Raid Cooldowns: Raid Tools elrendezés és kezelési alapértékek, Composition/launcher
  és egérkötések, Healer Mana, Combat Time; a PallyPower, Visual Plan, raidkezelő és
  többi új panel ElvUI mozgatói.
- Auctions: közös launcher, társablakok csatolása, Auction/Recipe/Guide/Disenchant
  és launcher mozgatók; külön bag launcher megjelenítése, személyes DE-szabályok nélkül.
- GuildDKP: új management/operations/launcher pozíciók és a hét natív mozgató.
- GearLens megjelenítés: csatolás, launcher és audit/launcher mozgatók. A tárgy-,
  class-/spec-szűrők és a kiválasztott advice profil továbbra is karakterhelyiek.
- Carbonite Revisited: listaméret, launcher-mozgató, Social nézetenkénti ablakméretek.
- Raid Fails: az átméretezett review ablak mérete és a kompakt elrendezés jelölése.

A panelpozíciók a hozzájuk tartozó addon Saját / Közös / Szerepkör szerinti módját
követik; az általános ElvUI-profil nem írja felül ezt. Régi etalonból hiányzó új
layoutblokk nem állítja alaphelyzetbe a jelenlegi új paneleket. Az alkalmazás a
szükséges újratöltést jelzi; encounter, combat vagy érintett aktív művelet alatt vár.
A raid-/Visual Plan tartalom, premade, automatikus meghívás futó állapota, DKP és
személyes készlet/szűrők nem kerülnek át a megjelenítési blokkokkal.

A funkciócsoportok címes arany keretet kaptak. A beviteli mező fókusza tartós kék
kerettel és a támogatott natív kurzorvillogással látható; a mező/popup újranyitása
visszaállítja a helyes alapstílust. A keretek nem fogják el az egeret.

Frissítés után az érintett etalonkarakteren/talenten oldd fel az etalont, és
`/ruis capture` paranccsal ments újra. A Közös modulokat a beállított közös forráson
mentsd. Követőn `/ruis apply`, majd a kért `/reload`. Régi etalonok megmaradnak,
de az új mezők új capture nélkül nem állíthatók elő. WTF-törlés nem szükséges.

Offline bizonyíték: CURRENT_SYNC_RESULTS.json; részletes felmérés és hatókör:
CURRENT_SYNC_HU.md. Natív C render/egér/kurzor, secure frame és valódi kliensalkalmazás
külön játékbeli ellenőrzés; a csomag nincs élő játékra telepítve.

English: installed-provider list, opt-in dependency-safe activation, current native
panel/mover preferences with per-addon Own/Common/Role ownership, gold sections and
blue input focus. Capture again on the configured sources to populate new fields;
apply and reload followers when prompted. Personal data and plans remain local.

## Korábbi kiadás / Previous release

# RoleUISync 0.4.11 beta – csak saját karakterek

A DataStore core névlistája inspectelt és guildből megismert karaktereket is
tartalmazhat; az addonok profilkulcsai sem igazolják, hogy egy karakter saját.
A karakterlista, a darabszám és a masterválasztó most ugyanazt a saját névsort használja.
Automatikusan a helyben használt RUIS-karakterek és a személyes DataStore_Characters
mentéssel rendelkező karakterek jelennek meg. A régi saját elrendezések,
visszaállítási pontok és beállított masterek megmaradnak.

A korábban tévesen felvett, nem igazolt rekordokat elrejti, de nem törli.
Saját offline karaktert továbbra is felvehetsz a Karakter hozzáadása gombbal;
ha már volt hozzá adat, ugyanazt a rekordot kapod vissza. A későbbi helyi belépés
szintén igazolja a karaktert. A kézi hozzáadást és az igazolt eredetet a mentés megőrzi,
az etalonexport nem adja át másik fióknak.

Frissítés után /reload, majd /ruis. Új capture vagy WTF-törlés nem szükséges.
English: the character list and source selector now require local RUIS use,
a personal DataStore_Characters snapshot, or explicit manual registration.
Legacy unverified entries remain stored but hidden. Existing layouts, roles,
backups and configured sources are preserved; manual Add character recovers
an existing hidden record. No recapture or SavedVariables deletion is needed.

Offline: 9 ownership/UI scenarios, the original 0.4.10 defect reproduced,
and a read-only local saved-data replay: 65 visible names -> 12 own characters,
53 unverified records retained, no personal snapshots missing. Details and current
regressions: OWNERSHIP_RESULTS.json. No live installation or client test.

## Korábbi kiadás / Previous release

# RoleUISync 0.4.10 beta – egységes Mortoize / GRM design

A felület a GRM stílusát követi: kék Mortoize név, arany modul- és szekciócímek,
sötét panelek, váltakozó sorháttér és tartós kék kijelölés. A gombok, jelölőnégyzetek,
szerkesztőmezők, görgetősávok és a bezárógomb az ElvUI saját skinjét használják;
a font és a betűstílus az aktív profilt követi. ElvUI nélkül megmarad az önálló felület.
A Saját UI mentése és UI újratöltése gomb többé nem fedi egymást.

Ez megjelenési frissítés: új etalonmentés vagy adatmigráció nem szükséges.
A szinkronizálási módok, karakteradatok és védett WA-mentések változatlanok.
Telepítéskor az addonfájlokat frissítsd, a WTF mentéseket őrizd meg.

English: unified GRM-style Mortoize branding, native ElvUI controls and profile fonts,
persistent blue selection and alternating rows; standalone mode remains supported.
Fixed overlapping Save own UI / Reload UI buttons. No recapture or data migration needed.

Offline ellenőrzés: 20 designpróba, 2 felület-/natív skin tesztcsoport,
6 mentési/átviteli forgatókönyv és 18 forrásmentési ellenőrzés sikeres.
Az eredeti helyi ElvUI skin- és fontfüggvényekkel is vizsgálva; ez nem játékbeli renderpróba.
Részletek: DESIGN_RESULTS.json. A csomag nincs élő kliensre telepítve.

## Korábbi kiadás / Previous release

# RoleUISync 0.4.9 beta

A Modulok lapon az új beállításcsoportok alapból a közös forrást követik. Mindegyikhez választható szerepkör szerinti vagy saját mód. A forráskarakter megfelelő talentjén oldd fel az etalont, majd használd a `/ruis capture` parancsot. A követőn a `/ruis apply` tölti be a beállításokat. Ha a felület újratöltést kér, használd a `/reload` parancsot. A `/ruis save` továbbra is a saját karakter és talent állapotát menti.

| Addon | Mentett beállítások |
| --- | --- |
| Mortoize’s Raid Cooldowns | A parancs-, személyes és buffpanel mellett a bossválasztó helye, mérete, ikonjai, követése és láthatósága. A hívások nézete, a party fogyóeszköz-riasztás és a PallyPower kezelésének két főkapcsolója is menthető. |
| Mortoize’s Raid Fails | Megfigyelés, szabályonkénti engedélyezés, súlyosság és DKP-érték, jelentési és felülvizsgálati beállítások, az ablak és a minimapgomb helye. |
| Mortoize’s Auctions | Kezdőlicit-engedmény, ár-összehasonlítási alap, receptlista, szakmaablak, minimapikonok, beszerzési és buboréksúgó-beállítások. A kereskedői automatikus reagensvásárlás kapcsolója is a forrás beállítását követi. |
| DeathRollMate | Játékszabályok, tétalapértékek, kommunikáció, hang, visszaszámláló és ablakpozíciók. |
| Guild Roster Manager | Lista, rendezés, szűrés, megfigyelés, szinkron, ablak, minimapgomb és súgónyelv. |
| GuildDKP | A licitcsík és az öt kezelőablak pozíciója, csíkzárolás, katalógusnézet és súgónyelvek. |
| InspectData, PlayerAlias, GearLens | Az InspectData automatikus adatgyűjtési kapcsolói, a PlayerAlias megjelenítési és beolvasási kapcsolói, valamint a három addon nyelvválasztása. |
| MTR Visual Plan és MRT VisNote | A két felugró tervablak saját pozíciója, mérete és láthatósági beállítása. |
| Carbonite Revisited | Gyűjtögetési megjelenítési mód, új erőforrás-kategóriák, beépített helyek, horgászcél és súgónyelv. |

A raidkiosztásokat, személyes fogyóeszközöket és Seal-választásokat a Raid Cooldowns kezeli. A raid- és játékelőzmények, guildjogosultságok, automatikus guildírás, egyenlegek, licitengedélyek, aukciós készletek és listák, kézi aliasok, GearLens-profilszűrők és a vizuális tervek tartalma a saját adatbázisukban marad. A VuhDo External BuffWatch varázslatokat regisztrál a VuhDóban. A TargetProbe mentései diagnosztikai méréseket tartalmaznak.

## English

The Modules tab now includes Raid Fails, DeathRollMate, GRM, GuildDKP display, InspectData, PlayerAlias, GearLens help language and Visual Plan popups. Raid Cooldowns also captures its boss selector, Auctions captures workshop and buying preferences, and Carbonite Revisited captures current gathering options. New modules default to Common and support By role and Own. Capture an unlocked template on its source with `/ruis capture`, use `/ruis apply` on followers and reload when prompted. Old templates preserve settings they never captured. Raid plans, history, balances, personal gear filters and guild write permissions stay with their owners.

A kiadás Lua 5.1 tesztjei a forráskarakter, követő, saját állapot, régi etalon, export/import és hibából visszaállítás útvonalait ellenőrizték. Az offline eredményeket a COMMON_RESULTS.json tartalmazza. A játékbeli próba külön lépés.

## Korábbi kiadások / Previous releases

# RoleUISync 0.4.8 — forrásmentés, MRT Raid Cooldowns, kézi nameplate

Két reprodukált visszaállítási hiba:
1. A kézi /ruis capture frissítette az etalont, de nem a forráskarakter/talent saját
állapotát. A master belépéskor ezt a régi saját állapotot kapta vissza: a DK: Active
Presence helye és az MRT ExCD2 bekapcsolt állapota is visszatérhetett. Most a sikeres
kézi capture mindkettőt menti. A karakterhelyi mezők teljes saját állapotban maradnak,
az etalon szűrése változatlan. Sikertelen/zárolt capture nem írja át a saját állapotot.
Az automatikus capture nem kapott új írási jogot.
2. Az MRT-adapter csak VMRT.ExCD2.enabled-et írta, a már futó modult nem állította le.
Kikapcsolt snapshot most a telepített MRT saját Disable függvényét használja: split
oszlopok/főkeret elrejtése, timer/event/addon-message leállítás, checkbox frissítés.
Régi false érték natív nilre normalizálódik. Egy későbbi adapterhiba rollbackje
visszaállítja a korábbi bekapcsolt runtime-ot. Más MRT-beállítások továbbra is kérhetnek
reloadot. Az MRT profilok, automatikus zónaprofil-választások, note és kiosztások helyiek;
a RUIS ezeket nem törli vagy kapcsolja át.

WA-pozíciómentés: saját állapot hiányában is létrehozza a WA-pillanatképet. Zárolt
szerep-etalon esetén nem jelent hamis sikert, miközben a publikált pozíció régi maradna.
A /ruis capture továbbra sem írja át a külön védett WA-helyreállítási pontot.
A konkrét DK Presence vizsgálatban a friss etalon és a saját állapot eltért; a védett
mentés is régebbi volt. Mindkettő frissítéséhez a lent megadott explicit mentések kellenek.

Felhasználói pontosítás: nameplate főkapcsolók TELJESEN KÉZIEK. Ez felülírja a 0.4.7
azonnali combat-policy alkalmazását. nameplateShowEnemies/Friends/All nem kerül új
CVar-capture-be, és régi snapshotból sem alkalmazzuk (restore esetén sem). Az alkalmazott
ElvUI-profil showEnemyCombat/showFriendlyCombat mezője DISABLED: nem kapcsolgatja a
nameplate-eket harc kezdetén/végén. Kinézet, szín, méret, elrendezés továbbra is szinkron.
Nincs polling vagy kézi gombokat visszaíró loop. Az ElvUI layout OFF mód továbbra is OFF;
ekkor a natív ElvUI saját, RUIS által nem kezelt beállításait külön lehet konfigurálni.
Pet bar továbbra is minden kaszton natív pet-jelenlét alapján; tooltip CVar javítás megmarad.

Használat:
- Frissítsd az addonfájlokat, WTF-et ne törölj.
- Mortoize megfelelő forrástalentjén oldd fel az etalont, állítsd a DK Presence-t a
  kívánt helyre és kapcsold ki az MRT saját Raid Cooldowns funkcióját.
- /ruis wa save: az új hely a védett WA-mentésbe és a publikált etalonba kerül.
- /ruis capture: teljes etalon ÉS saját forrásállapot mentése. Utána /reload.
- Követőn /ruis apply, és a kért reload. Nameplate-eket ezután kézzel kapcsold, ahogy szeretnéd.
A régi személyes mentéseket nem módosítottuk eszközzel; minden új pozíció felhasználói
kézi capture-ből származik, nincs koordinátatalálgatás vagy automatikus protected overwrite.

English: successful manual source capture now also saves that character/talent's
own UI, preventing login from restoring stale WA geometry or MRT enabled flags.
MRT ExCD2 OFF applies its native Disable method; rollback can re-enable the previous
state. Locked WA position saves fail explicitly, and WA-only save can create missing
own state. Protected recovery snapshots remain separately saved. Nameplate main
visibility switches are manual: ignored even in old templates, and managed ElvUI
profiles disable combat visibility automation. Appearance still syncs. Unlock source,
arrange the aura/disable MRT cooldowns, /ruis wa save, /ruis capture, then reload.

Offline: 25 native MRT checks; 18 source-state/WA checks with old-ZIP reproduction;
36 display checks; 40 COMMON, 46 Auctions/pet, 103 WA/Carbonite/GearLens, native Omen,
idle and ecosystem regressions. No live installation or client verification.

## Previous release / Előzmény

# RoleUISync 0.4.7 — Pet, nameplate és spell-tooltip szinkron

A felhasználó pontosítása felülírja a 0.4.6 kaszt szerinti petbar-korlátját.
Minden kaszton engedélyezett pet action bar, a natív secure visibility alapján:
[pet,novehicleui,nobonusbar:5] show;hide
Pet van: megjelenhet; pet nincs: rejtett. DK/warlock/mage és más kaszt sincs tiltva.
Vehicle/bonusbar esetén a natív korlátok maradnak. A geometria és stílus közös;
pet unitframe-et, action slotokat, spellkiosztást nem módosít. ElvUI layout OFF marad OFF.

Nameplate: az ElvUI UpdateAll az appearance-t és motionType-ot frissíti, de a
showEnemyCombat/showFriendlyCombat szabályt csak a következő combat event alkalmazza.
A RUIS most a betöltött profilhoz azonnal meghívja a natív PLAYER_REGEN_ENABLED
nameplate-kezelőt, harcon kívül, inicializált/engedélyezett modulon. DISABLED automatika
mellett a kézi CVar-kapcsolók maradnak; TOGGLE_ON/TOGGLE_OFF az aktuális profil szerint.
Nincs időzített vagy folyamatos újrakényszerítés. Rollback visszaállítja a korábbi flaget.
A nameplateAllowOverlap most a CVar-mentésben is szerepel; ElvUI-nál a profil motionType
beállítása továbbra is a natív megjelenítés tulajdonosa.

Spell-tooltip: az UberTooltips kliens-CVar hiányzott a mentésből. A telepített natív
LibActionButton ennek alapján választ ElvUI default anchor vagy ANCHOR_RIGHT ágat;
az ElvUI combat/modifier/actionbar tooltip-szabályai is az anchorúthoz kapcsolódnak.
Most capture/apply/export/import kezeli ezt az értéket. Az ElvUI tooltip.visibility
profilbeállításai továbbra is a profil részei, nem kényszerítjük őket mindig láthatóra.
Régi mentésből hiányzó CVar nem jelent sem 0-t, sem 1-et: friss capture szükséges.

Használat:
1. Frissítsd a RoleUISync addonfájljait, a WTF-et őrizd meg.
2. A beállított forráskarakteren/talenten ellenőrizd a kívánt megjelenítést,
   oldd fel az etalont, ha zárolt, majd /ruis capture és /reload.
3. Követő karakteren /ruis apply, és kérésre /reload.
A CVars modul COMMON/ROLE választása megmarad: COMMON esetén a Common forráson ments.
Az ElvUI layout ROLE beállításánál a megfelelő szerep etalonján ments.
A pet- és nameplate-életciklusjavítás már régi profilra is hat; az új CVar-adatokhoz
kell új capture. A forrás beállításait és védett mentéseit nem írjuk át automatikusan.

English: pet actions use native pet-presence visibility on ALL classes, removing
0.4.6's DK blacklist. Native nameplate out-of-combat policy runs immediately after
ElvUI profile application, without periodic enforcement. UberTooltips and
nameplateAllowOverlap are now captured/transferred; native profile motionType retains
ownership when ElvUI is active. Existing COMMON/ROLE/OFF choices stay intact.
Capture again on the configured source to include previously missing CVars, persist,
then apply followers and reload when requested. Existing tooltip hide/modifier rules
remain intentional profile preferences. Auction restore fix and three-panel support remain.

Validation: 32 display checks with actual installed nameplate handlers and action-button
tooltip function; previous ZIP reproduction; export/import, rollback, all ten classes.
46 Auctions/pet, 40 COMMON, 103 WA/Carbonite/GearLens, native Omen, idle and ecosystem
regressions. Offline only, no live installation/client test. SavedVariables read-only.

## Previous release / Előzmény

# RoleUISync 0.4.6 — Auctions betöltés és kasztfüggő pet bar

A 0.4.5 minden Auctions háttérmunkát nyitott aukciósháznak / foglalt kereskedésnek
jelzett. A teljes RUIS alkalmazás emiatt visszagördült zárt AH-nál is.
Reprodukálva a régi ZIP-pel: bags, maintenance, mail, professionProgress, farmRoute.
A javítás a natív Auctions preferenciakezeléséhez igazodik: a rutin háttérmunkák
nem tiltják az apply-t. Tényleges nyitott AH, scan, trade, procurement vagy commit
változatlanul tilt; ezek külön, pontos okot írnak. Adatot és jobot nem töröl.

ElvUI layout alkalmazásakor a pet bar enabled kapcsolója célkarakter-függő:
- HUNTER: bekapcsolva; natív [pet,novehicleui,nobonusbar:5] show;hide szabály.
  Pet nélkül továbbra is rejtett, nem üresen állandóan látható sáv.
- DEATHKNIGHT: kikapcsolva, a felhasználó kérése szerint, mindkét talenten.
- Más kaszt: saját célprofil/talent kapcsolója és visibility szabálya megmarad;
  új profilnál saját aktuális profil, ennek hiányában natív alapérték.
A közös geometria/stílus továbbra is átkerül. Ez a pet ACTION BAR, nem a pet unitframe.
Az ElvUI layout OFF módja változatlan. Sikertelen tranzakció visszaállítja az eredeti
pet-kapcsolót is. A védett etalon tartalmát nem módosítja a céloldali korrekció.

Használat: addonfrissítés után /ruis apply, és ha kéri, /reload.
Ehhez a javításhoz nem kell új capture; régi etalonokra is érvényes.
A tényleges kereskedés befejezése / AH bezárása továbbra is szükséges.

English: routine Auctions background jobs no longer falsely reject a saved UI
restore. Real open-AH, scan, trade, acquisition and commit guards remain with
accurate messages. No job cancellation or database deletion. ElvUI pet action-bar
geometry remains shared, but Hunter is enabled with the native pet-presence rule,
Death Knight is disabled as requested, and other classes keep their local target
profile visibility. Rollback restores previous values. Apply existing templates;
no new capture is required. Reload when requested.

Offline validation: 46 targeted checks, including old-ZIP reproduction and native
ElvUI preference inspection; 40 COMMON, 103 integration checks; Omen and idle
regression; ecosystem audit. No live installation or in-game verification.

## Previous release / Előzmény

# RoleUISync 0.4.5 — Raid Cooldowns panelpozíciók

Mindhárom panel támogatott: commandPanel, personalActions, buffWatch. Teljes natív anchor/relativePoint/x/y, skála és elrendezés. A buffpanelből csak kijelző-/emlékeztető-preferenciák; food, potion, elixír, Seal-stratégia és név szerinti kiosztások nem kerülnek át.

A Raid Cooldowns settings modul Common/Role/OFF beállítása marad. Régi mentésben hiányzó buffpanel nem törli a jelenlegi buffpanelt. Új capture üres blokkot is megőrzi a tranzakciós rollbackhez. Aktív mozgatás (buff is), harc vagy encounter alatt apply tiltott. Frissítés után a beállított etalonkarakteren/talenten /ruis capture; követőn /ruis apply és a kért reload. Az etalon feloldása szükséges lehet a saját beállításod szerint. Nincs automatikus védett etalonfelülírás.

40 célzott COMMON próba, benne új hárompaneles anchor, export/import, karakterhelyi fogyóeszköz-megőrzés, régi snapshot és rollback teszt. Teljes kapcsolódó integráció/idle/Omen és közös audit külön futtatva. Élő kliensre nem telepített és élő render nem tesztelt.

English: all three Raid Cooldowns panels now retain complete native geometry. Buff consumables and Seal strategy stay character-local. Legacy templates without buffWatch preserve the current panel; new empty captures support rollback. No apply during combat/encounter/drag. Capture again on the configured Common/Role source, then apply and reload followers. No automatic overwrite of protected templates. Offline tests only.


## Previous release / Előzmény

# RoleUISync 0.4.4 — Raid Cooldowns és Auctions COMMON

Két új, külön kapcsolható modul: Raid Cooldowns settings / Raid Cooldowns beállítások
és Auctions settings / Auctions beállítások. Mindkettő alapból COMMON; ROLE és OFF is
választható. Az addonok opcionálisak. Az Enable / disable addons modul ismeri őket,
de ez a modul továbbra is alapból OFF; ha használod, állítsd Common módra.

Raid Cooldowns: nyelv, hang, figyelés, automatikus mód, saját/mindenki nézet;
vezérlőpanel és saját panel pozíciója, mérete, skálája, átlátszósága, növekedése,
térközei, láthatósága, fogantyúja, rögzítése és rejtett képességei.
A boss-/raidtervek, név szerinti célpontok, prioritások, kizárások, paladinkiosztások,
élő cooldownok, tesztállapot és előzmények nem kerülnek át.

Auctions: nyelv, ablakskála, tooltip, scan/piacválasztás, megőrzési és feldolgozási
beállítások, alap feladási/árazási beállítások és szakmapreferenciák.
Áradatbázis, tranzakciós napló, készlet, vásárlási listák, mentett keresések,
tárgyszabályok/csoportok és folyamatban levő műveletek nem kerülnek át.
Az Auctions saját mentése fiókszintű: a Common ezt a közös konfigurációt tölti vissza,
nem hoz létre karakterenként külön aukciós adatbázist.

Használat:
1. Frissítsd a RoleUISync addonfájljait, a WTF mentéseket őrizd meg.
2. A beállított Common forráskarakteren és talenten legyen betöltve mindkét addon.
3. Állítsd be őket, szükség esetén oldd fel az etalont, majd /ruis capture.
4. /reload vagy kijelentkezés után a követő karakteren /ruis apply.
5. Változáskor a RUIS reloadot kér; végezd el a nyelv és natív panelek teljes betöltéséhez.
Régi etalonból ezek a modulok hiányoznak: új kézi forrásmentés szükséges.
Aktív encounter vagy panelmozgatás közben a módosító Raid Cooldowns apply leáll;
Auctions alkalmazás előtt zárd be az AH-t és várd meg a háttérmunkák végét.
Ilyenkor a korábbi beállításokat visszaállító tranzakció fut, később /ruis apply.
Automatikus alkalmazás továbbra is csak belépéskor és tényleges talentváltáskor.

English:
Two optional modules, Raid Cooldowns settings and Auctions settings, default to
COMMON and also support ROLE/OFF. Capture on the configured common source character
and talent, persist through reload/logout, then apply on the follower. Old templates
need a new manual capture. Accept the RUIS reload prompt after changed preferences.
Raid synchronization covers general monitoring/display preferences and both panels;
raid plans, named assignments, paladin policies, runtime state and history remain local.
Auctions synchronization covers general UI, scan, pricing defaults and profession
preferences; markets, ledger, inventory, shopping lists, saved searches and item/group
rules are excluded. Auctions storage remains account-wide. Enable/disable management
recognizes both addons but remains opt-in. Active encounters, drags, AH sessions and
auction background work block changed preferences; retry Apply when finished.

Validation: 30 targeted Lua 5.1 checks using actual addon initialization/defaults;
103 WA/Carbonite/GearLens integration checks; 12 native Omen checks; idle benchmark;
current ecosystem audit. Export/import, COMMON/OFF, old-template gaps, optional addons,
data preservation and transaction rollback covered. No live installation or client test.

--- Previous releases ---
# RoleUISync 0.4.3

A mentett UI bejelentkezéskor és tényleges talentváltáskor töltődik be.
Az etalont a **Mentés most** vagy a `/ruis capture` menti. A **Saját UI mentése**
és a `/ruis save` az aktív talent saját elrendezését rögzíti. A forrás és a
szabályok módosítása után az **Alkalmazás most** vagy a `/ruis apply` tölti be
az elrendezést. Kijelentkezéskor a már elkészült mentések kerülnek lemezre.

Saved layouts apply on login and actual talent switches. Capture the source or
save the active talent's own UI explicitly. Use **Apply now** to load changes on demand.

# RoleUISync 0.4.2 — Omen3

Az Omen3 korábban nem szerepelt a támogatott RUIS-modulok között. Most külön Omen3 modul, alapértelmezetten ROLE módban menti a natív Omen3DB AceDB-profilt: ablakpozíció, méret, skála, sávok, betűk, színek, láthatósági szabályok és figyelmeztetések. COMMON és OFF mód is választható. Az élő threatadatokat nem másolja. A cél saját RoleUISync karakter/talent profiljába állít vissza; az Omen natív OnProfileChanged callbackje érvényesíti a változást.

Frissítés után Mortoize megfelelő talentjén oldd fel az etalont, ha zárolt, majd /ruis capture és /reload vagy kijelentkezés. Khamadore tank talentjén /ruis apply. A korábbi etalonban még nincs Omen snapshot, ezért új forrásmentés szükséges. Omen legyen betöltve a forráson és a célon. Az új modul alapmódja szerepkörönkénti, ezért a healer saját etalonból kaphat másik Omen-elrendezést.

English: Omen3 is now a dedicated module, defaulting to ROLE. It captures the native AceDB profile, including position, dimensions, scale and display/warning settings, and applies it through Omen's native profile callback. COMMON and OFF are supported. Runtime threat data is not copied. Unlock the source template if needed, /ruis capture on the source talent, persist with reload/logout, then /ruis apply on the follower. Old templates require a fresh source capture.

Offline validation uses the installed Omen 3.0.9 AceDB library and original SetAnchors/OnProfileChanged methods. Live-client rendering has not been tested.

--- Previous releases ---
# 0.4.1: Carbonite és teljes WA-pozíciómentés

KARAKTERELRENDEZÉS ÉS ROLEUISYNC
A Tools and maintenance / Eszközök és karbantartás oldalon a Source character listából realm.karakter szerint válassz forrást, majd Import window layout. A megerősítés után reload történik. Ez ablak-, lista- és eszköztárelrendezést másol külön táblákba; quest, taxi, node, social és támadóhistory nem kerül át. Későbbi mozgatás nem módosítja a forráskarakter mentését.

RUIS-követőnél a kézi Carbonite importot a következő RUIS alkalmazás felülírhatja. Tartós etalonhoz a közös forrás karakteren/talenten készíts mentést. A Carbonite positions és Carbonite Revisited settings modul COMMON módban a common source etalonját használja. Hiányzó snapshot esetén a státusz most megnevezi a hiányzó modult; nem állít teljes visszaállítást. A punk kapcsolók, limit, TTL, figyelmeztetés és HUD-méret is átvihető. A valódi támadólista és személyes történet helyi marad.

Mortoize → Khamadore tank példa: Mortoize 1. talentjén a RUIS áttekintésében oldd fel a Tank/DPS etalont. A /ruis wa save all az ÖSSZES WA geometriáját menti és publikálja; az előző csoportkijelölést nem törli. Ez explicit master-művelet, nem automatikus mentés, és zárolt etalonnál megáll. Ezután /ruis capture menti a többi modult, köztük a Carbonite-ot. /reload vagy kijelentkezés írja lemezre. Khamadore tank talentjén /ruis apply, majd ha kéri, /reload. A WA triggerek, scriptek és load szabályok nem változnak. Új import eltérő UID-jaihoz a külön /ruis wa restore használható, a szigorú automatikus UID-egyezés megmarad.

CHARACTER LAYOUTS AND ROLEUISYNC
In Tools and maintenance, choose a realm.character in Source character, then use Import window layout. Confirmation reloads the UI. Window/list/toolbar layouts are deep-copied; quest, taxi, node, social and attacker history are not transferred. Later movement does not change the source character layout.

For a RUIS follower, the next RUIS apply may replace a manual Carbonite import. Capture persistent templates on the configured common source character and talent. Carbonite positions and Carbonite Revisited settings in COMMON mode use the common-source template. Missing snapshots are now listed in status rather than reported as a complete restore. Punk flags, limits, TTL, warnings and HUD dimensions are supported; actual attacker history and personal data stay local.

Mortoize to Khamadore tank example: on Mortoize talent 1, unlock the Tank/DPS template in the RUIS overview. /ruis wa save all explicitly saves and publishes ALL WA geometry while retaining the old root selections. This is a master action, not automatic capture; a locked template blocks it. Then /ruis capture saves the remaining modules, including Carbonite. Reload or log out to persist. On Khamadore tank, /ruis apply, followed by reload when requested. WA triggers, scripts and load rules are unchanged. For new imports with changed UIDs, use the separate /ruis wa restore; automatic synchronization retains strict UID matching.

--- Previous releases ---
# Role UI Sync 0.4.0

First general beta for the original **World of Warcraft WotLK 3.3.5a client**.
English and Hungarian configuration interface. No mandatory addon libraries.
Classic Wrath clients use a different API and are not this release's target.

## 0.4.0 protected WA positions, Carbonite and character-local GearLens

**Save WA positions**, **Restore WA positions**, and **Undo WA restore** are
available in the WA/Merfin dialog. Restore is also on the module page and through
`/ruis wa restore`; save and undo use `/ruis wa save` and `/ruis wa undo`.

On each role's master and talent, arrange the UI once and save the WA positions
before importing another Merfin pack. These protected saves are separate from
automatic source capture, so a later import cannot replace the saved layout.
Existing published role geometry seeds the first save when available. Own UI
and disabled WA synchronization use separate character/talent saves. Followers
can restore their role's save, while only its master can replace it.

The dedicated restore changes only saved geometry. Current triggers, conditions,
scripts, UIDs and load rules remain intact. It matches by UID first, with a
same-name/type fallback for this explicit operation; recorded parent groups must
also match when falling back. Stable-UID renamed anchors are remapped. Ambiguous
or missing entries are skipped and counted. New auras outside the saved layout
are kept. Close the native WA/keybinding editor and leave combat before restoring.
Ordinary automatic synchronization retains strict UID matching. The last WA-only
restore can be undone on the same character and talent without restoring other UI.

**Carbonite positions** and **Carbonite Revisited settings** are new modules,
both defaulting to **Common**. Visit the common-settings master after upgrading
to capture them. Placement uses Carbonite's native saved window layouts, including
scale and alternate layout sizes, instead of moving only its visible frames.
The adapter suppresses the native old-position writeback during restoration;
old generic Nx frame copies cannot overwrite these managed positions. Window
visibility and the current normal/maximized/minimized mode stay local.

Revisited synchronizes ElvUI appearance toggles, native UI preferences, map
display preferences and gathering-display filters. Personal quest progress,
taxi history, observed/imported nodes, social records and map pan coordinates
are never included. Some native preference changes request a reload.

**GearLens preferences stay character-local.** Item quality selections, class/spec
filters, advice spec and other `gearLens` profile settings are excluded from the
published ElvUI template and exported codes. Applying a layout preserves the
current character's owned target-profile settings; a new talent profile starts
with that character's current settings. Existing per-talent choices are retained.
Old templates containing GearLens preferences cannot overwrite them either.

The pooled UI and compact 0.3.0 SavedVariables format are retained. Close WoW,
overwrite the addon files and restart to update; keep the existing WTF files.

## 0.3.0 memory optimization

The configuration now pools its frames, labels, textures and list controls.
Reopening pages, selectors and dialogs reuses the existing widgets instead of
leaving another hidden copy in WoW's UI registry. Closing transfer dialogs also
releases the export text and parsed import preview.

Captured snapshots share identical tables internally. Master templates, local
talent states and the three recovery points keep their independent values,
while identical portions of WA geometry and addon profiles are stored once.
Updates replace the changed snapshot instead of mutating shared snapshot data.
Background capture no longer repeatedly deep-copies every complete snapshot.

SavedVariables use a compact data-only reference graph at logout. Login restores
the same runtime schema, including sources, talent assignments, exclusions,
private key maps and recovery points. Existing 0.1.x/0.2.0 data is migrated
automatically. Export/import codes retain their existing `RUI1` format.

**Upgrade:** close WoW, retain a backup of your current `RoleUISync.lua` saved
variables, overwrite the addon files, and restart the client. Nothing in WTF
needs to be deleted. Once 0.3.0 writes the compact saved format, reverting to
0.2.0 or earlier also requires restoring its previous SavedVariables backup.
Keep the backup until you have checked your sources and both talent layouts.

Measured with the user's saved data in the Lua 5.1 test runtime:

| Measurement | 0.2.0 | 0.3.0 |
| --- | ---: | ---: |
| Retained test VM memory with saved data | 11.32 MiB | 4.50 MiB |
| Unique tables in the saved configuration | 23,401 | 3,574 |
| Serialized configuration, same test serializer | 5,369,395 bytes | 960,864 bytes |
| Added widgets after 20 warmed navigation cycles | 12,800 | 0 |
| Temporary allocations over 10 unchanged captures | 65.77 MiB | 17.60 MiB |

These are reproducible fixture measurements, not a live WoW addon memory
counter. The file size produced by WoW's own serializer can differ. Identical
garbage collection in both test versions measures retained memory; the addon
itself does not force collections. Live counters are available through
`/ruisync memory`. Detailed results are in `TEST_RESULTS.json`.

## 0.2.0 ElvUI-style interface

The configuration has a new vertical sidebar, separate Tank/DPS and Healer
source panels, alternating character/module rows, and a consistent flat style
for buttons, dropdowns, checkboxes, scroll bars and editors. WA/Merfin, character
entry, import and export dialogs share the same design and foreground handling.

When ElvUI is running, the interface uses its configured font, accent color,
background, border and blank texture. Without ElvUI it uses a built-in dark
style and the client's standard font. The window scales down to fit smaller UI
canvases and dropdowns open below their control and stay clamped to the screen.
Reopen the configuration after changing the ElvUI theme to refresh its colors.

This update retains the existing sources, talent roles, excluded characters,
templates and backups. Close WoW, overwrite the addon files and restart to update
from any 0.1.x beta. The UI redesign does not change the synchronization rules.

## 0.1.2 character discovery and dialog fixes

Characters are discovered automatically at login and when the configuration
opens. Like Altoholic, discovery uses DataStore's account/realm/character API,
including every account and realm already known to DataStore. Loaded DataStore
saved data and character profile keys in supported addons provide a fallback.
DataStore and Altoholic remain optional. The Characters page has a **Refresh
list** button for newly shared data, and shows the known-character count.

Discovery preserves existing roles, exclusions, sources and saved layouts.
Class and level are shown when available; roles are still assigned explicitly
per talent. Use Capture now on the selected source talent to publish its template. The game cannot enumerate unrecorded offline characters or read
another account's files; cross-account discovery needs already loaded shared
data, such as the user's common SavedVariables or Altoholic account sharing.

The WA/Merfin, import/export and character dialogs now render above the main
window and intercept clicks on their backgrounds. Nested dropdowns render above
their dialog's controls.

To update from 0.1.0 or 0.1.1, close WoW, overwrite the addon files with this
release, and restart. Saved configuration and recovery points are retained.

## 0.1.1 hotfix

Fixes the WotLK `ScrollFrame_OnLoad` nil concatenation error in dropdowns,
the character list, the WA group list, and the import/export editor. Every
scroll frame now has its own name, including when a page or dialog is reopened.
The widget tests now model the original template's named scrollbar lookup and
reproduce the failure in the previous release.

To update from 0.1.0, close WoW, overwrite the addon files with this release,
and restart. Existing sources, role assignments, templates and backups are kept.

## Install

1. Close WoW and keep a copy of your existing WTF folder.
2. Extract the ZIP's `Interface` folder into the WoW directory. The final path
   must be `Interface/AddOns/RoleUISync/RoleUISync.toc`.
3. Restart the client and enable **Role UI Sync**. Open `/ruisync` or `/ruis`.

The release contains addon source and documentation, not somebody else's WTF
or WeakAuras configuration. It can be shared as-is under the MIT license.

## Set up the two sources

Prepare the UI you want to use, then open **Overview / sources**. For Tank/DPS
or Healer, click **Use current character + talent**, or select a registered
character and talent slot and click **Set source**. A source is identified by
character, realm and talent slot. One character can supply both templates from
different talents. The same talent cannot supply both roles.

On the selected source talent, choose **Capture now** or run `/ruis capture`.
Use **Save own UI** or `/ruis save` to save the active talent's personal layout.
**Lock template** protects the published template. Reload or log out to write
the saved layouts to disk.

## Assign characters and talents

On **Characters / talents**, assign each slot to **Tank/DPS**, **Healer**, or
**Own UI**. Assignments are explicit; a respec is flagged rather than silently
changing the selected role. The **Own UI** checkbox excludes both talents of a
character. A single talent can also be independent while the other follows.

Saved layouts apply at login and after the active talent changes. Use **Apply now** or `/ruis apply` to apply configuration changes immediately. In combat or while editing
bindings/auras, the operation waits. Missing templates leave the current UI in
place. New characters initially follow Tank/DPS; select Own UI if preferred.

Each character/talent receives its own addon profile instead of pointing all
characters at one mutable source profile. Native AceDB dual-profile switching
is disabled for managed databases to avoid two independent profile switchers;
Role UI Sync owns the two talent views. Previous dual-spec flags are recorded in
the character's saved settings.

Own UI begins from the layout the addon first records for that character/talent.
It cannot reconstruct an older UI it has never seen. Managed WA geometry, Cell
appearance and selected global UI settings are restored from that local state
on later visits. Shared aura definitions, custom scripts, load conditions, raid
notes and other non-appearance data remain governed by their original addons.

## Choose what follows a template

Each group on **What to sync** can use **By role**, **Common**, or **Own / off**.
The common source can be either role; a third source character is not needed.

Default role groups: ElvUI normal/private profiles, ShadowedUnitFrames,
MerfinPlus, Cell, Skada, WA geometry, addon windows and action bar bindings.
Default common groups: ElvUI global appearance, DBM, MRT appearance, chat and
supported UI CVars/combat text. Addon enable/disable synchronization is off by
default and limited to the supported UI addons.

Action bar bindings include normal action slots, mouse/modifier/secondary keys,
ElvUI's sixth bar and direct ElvUI bar-button CLICK commands. Source keys win
conflicts on followers. Spells, macros and items placed on the bars are never
copied. Separate pet/stance/direct-spell key bindings are not source templates.
Local recovery tracks displaced keys so switching roles can restore an earlier
non-action command. Followers save to character-specific bindings, not to the
account-wide binding set.

Cell click-casting spells, DBM boss statistics and MRT note text, assignments,
roster/history data are not source-template contents. MRT source profile names
are not selected on followers; only the chosen appearance fields are applied.

## WeakAuras and optional Merfin adapter

Open **WeakAuras groups / Merfin** to choose all groups or selected root groups
including their descendants. Geometry includes offsets, anchors, size, scale
and group layout. Matching uses UID, so a renamed aura is still recognized and
a different aura with the same name is not overwritten. Aura definitions are
not created by this addon: install the same aura pack separately when needed.
Custom fonts, textures and other media also need to exist on the receiving client.

Merfin panel alignment is optional and off for fresh installations. Select the
source Main Panel separately for each role, or use class-based auto-detection.
For classes with multiple spec panels, explicitly select the intended panel.
Equivalent Main/Top/Resource/Minor Cooldown/Defensive/Cast Bar panels receive the
source position, with anchors remapped to the target panel prefix. Class spell
logic and per-class icon content are preserved. Generic WA packs do not need
the Merfin adapter; their existing UIDs and selected groups are sufficient.

## Recovery and transfer

Before an apply, the addon keeps a recovery point for the current character.
The most recent three are retained across its two talents. **Restore** requires
the corresponding talent to be active; it sets that talent to Own UI and pauses
its source publishing. Failed applications attempt to restore the preceding
state, including earlier successful adapter changes.

Export/import codes carry published templates and synchronization rules.
They omit character registries, source assignments, recovery points and local
full binding maps. Imports are checked before the explicit Apply button is
enabled. Imported templates start locked. Use **Apply now** to load the imported layout immediately. Existing local character/source
choices are preserved. **Undo last import** restores the preceding templates
and rules. The codec reads data only; it does not execute pasted Lua.

Within one normal account, addon SavedVariables provide the shared storage.
Separate accounts/installations require export/import or an independently
configured shared SavedVariables folder. The addon does not create filesystem
junctions, exchange messages, or provide live cross-client synchronization.
Sequential client use is supported; simultaneous shared-file writers can still
overwrite one another's files.

## Upgrading from MortoizeUISync

When the older controller is loaded on the first startup, its saved template is
offered as the initial Tank/DPS template automatically. The source comes from
its saved identity, not an embedded character name. Check the source talent
selection in the new configuration; the old format did not identify talents.
The new controller pauses and disables the older addon to avoid two writers.
After the first successful migration, keep only Role UI Sync enabled.

If the old addon was disabled before its data could be loaded, the new addon
starts with no source template; use the current prepared UI as a new source.
Existing old saved files are not deleted.

## Compatibility and validation

Adapters were developed against ElvUI 6.09, MerfinUI 7.8/MerfinPlus 2.83,
DBM Warmane 10.1.13 alpha, MRT 5.1.4, Cell r279-beta, Skada 1.8.87,
ShadowedUnitFrames 3.2.12 and WeakAuras 5.22.1. Forks with different APIs or data
structures may need an adapter update. Missing addons are skipped and displayed
in the configuration; addon versions are shown where available.

Module activation, some Cell general settings and MRT appearance changes may
need a reload. The configuration reports this; it never reloads automatically.
After a reload, cached frames are checked against staged local data rather than
assuming that changing SavedVariables also moved an already-created frame.

Automated Lua 5.1 tests cover source authority, dual talents, exclusions, common
settings, recovery, errors, transfers, interface construction and installed
ElvUI/AceDB regressions. WA tests use a real 1,718-aura geometry topology without
executing its scripts. Results are in `TEST_RESULTS.json`. A full in-game visual
test is still required for this first beta. No live game files were modified
while generating this release.

Commands: `/ruisync`, `/ruis`, `/ruis apply`, `/ruis capture`, `/ruis off`,
`/ruis on`, `/ruis save`, `/ruis memory`, `/ruis wa save`, `/ruis wa restore`, `/ruis wa undo`. Automatic synchronization can be paused while keeping a one-shot
manual apply available.

</details>
