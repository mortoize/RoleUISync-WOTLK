# RoleUISync 0.4.15 beta — Raid Cooldowns beta93 beállítások

A legfrissebb kiadott Raid Cooldowns 0.1.0-beta93 alapján az adapter az új mana-warning, értesítési és AutoInvite beállításokat is menti. Az új mezőkhöz a feloldott etalonkarakteren/talenten új `/ruis capture` szükséges; Közös módban a kijelölt közös forráson. Követőn `/ruis apply`, majd a kért `/reload`. Saját mentés: `/ruis save`.

Újonnan menthető:

- Healer Mana: warning főkapcsoló, csak harcban, külön low/critical kapcsoló és DBM-hang. A low 2–100 és critical 1–99 teljes natív tartomány elfogadott, critical mindig low alatt.
- Saját és mások értesítései: warning, hang, voice, timer bar, countdown és előjelzés; alap-, ability-, rule-, buff- és utility-bejegyzések.
- AutoInvite: pontos, kis/nagybetű-érzékeny jelszó, guild/whisper csatornák, guild/friends/anyone és rangszűrés, numerikus ranglista, minimumszint és maximális létszám. Az etalonexport az AutoInvite jelszavát is tartalmazza.
- Súgó nyelve, RL boss summary ablakhelyzete/skálája, Buff Watch elrejtett elemei és a Raid Tools migrációs jelzője.
- A Raid Operations nyolcadik natív mozgatója. Az általános ElvUI-profil sem írhatja felül a dedikált Saját/Közös/Szerepkör módját.

A régi mentésből hiányzó `raidPreferencesV2` blokk semleges az új mezőkre. Alkalmazás nem indít AutoInvite-ot vagy meghívást. Aktív AutoInvite/pending meghívás mellett a belépési feltételek nem módosulnak; harc, encounter, raidművelet és normál címsorhúzás alatt a módosítás vár. Régi szavak/kódok kompatibilitási mezői és a natív passwordVersion megmaradnak.

A raid-/premade-/Visual Plan tervek, kiosztások, előzmények, paladin kivételek és karakteres fogyóeszközválasztás az eredeti adatgazdánál maradnak. A futó meghívási sor, listener állapota, warning epizódok és más runtime-állapot nem lesznek etalonadatok.

Ellenőrzés: 16 célzott forgatókönyv az eredeti MRC beta93 ZIP natív Lua-kódjával; a korábbi RUIS 0.4.14 két hibájának reprodukciója, valós logout-handler, friss VM, második talent, export/import, módok, rollback, hiányzó provider, natív értesítési olvasók és műveleti guardok. A régi RUIS regressziók is futnak. Ez offline ellenőrzés; nem élő kliens-/hang-/secure-frame próba. A Raid Cooldowns forrása és a WTF nem módosult.

## Korábbi audit

# Beállításmentési audit — 0.4.13 beta

A 0.4.12-es csomagból reprodukálható, hogy több új megjelenítési beállítás kimaradt az etalonból és az exportból. Az aktuális Healer Mana 200×20-as alapméretét a régi 250/32 minimum ráadásul hibának tekintette: emiatt a teljes kézi mentés meghiúsulhatott. A RUIS adaptere most a jelenlegi kompakt listát és a történeti panelméreteket is elfogadja. A Raid Cooldowns forrása nem módosult.

Új, külön opcionális `preferencesV1` blokk menti a következőket:

- Carbonite: launcher elrendezése, oszlopszám, ikonméret, hézagok, főgombméret, nyitottság, ikonsorrend és Favorites nyelve.
- PlayerAlias: Main, GRM-feloldás, score, spec, professions és freshness megjelenítési kapcsolók.
- GRM: ablakméret/átlátszóság, tooltip- és XP-megjelenítés, naptár idő/hétkezdés, nézetrendezés és összecsukás, helyi reminder engedélyezés/küszöbök.
- GuildDKP: licitcsík szélessége, UI nyelve, launcher láthatósága/szöge és a bid watch megjelenítési kapcsolója.
- DeathRollMate: elszámolási ablak pontja, relatív pontja és X/Y helyzete.
- GearLens: tooltip részletek, score, badge és legend megjelenítési kapcsolói.
- RUIS Raid Cooldowns adapter: Healer Mana listaverzió, fontméret, oszlopok, irány, térközök és cím.

A meglévő mezők, például a Carbonite natív W/Social méretek, gathering/Punk opciók, nyelv, a többi addon megjelenítése és moverei a korábbi adaptereken maradnak. Auctions, InspectData és Raid Fails aktuális támogatott mezőihez nem kellett új blokk.

Régi sablonból hiányzó `preferencesV1` nem írja felül ezeket az új beállításokat. Az új blokkok mély másolatok; az élő addon módosítása nem változtatja meg a mentést. Az üres új blokk teljes projekció: sikertelen alkalmazáskor a korábban hiányzó nested beállítás is visszaállítható. A natív táblahivatkozások és privát testvéradatok megmaradnak. Harc és az érintett aktív játék/raidművelet védelme az új mezőknél is érvényes.

Nem része a szinkronnak a GRM guild-/készlet-/reminder-előzmény és megosztási/mail-body engedély, a GuildDKP pénzügy/licitprofil/raidterv, a DeathRollMate ledger, a GearLens tanácsadási profil és karakteres szűrők, a Carbonite Favorites tartalma, támadólista és megfigyelések, valamint a futó raidműveletek és protected WA checkpoint. Ezek továbbra is az eredeti adatgazdánál maradnak.

Használat: frissítés után az érintett feloldott etalonkarakteren és talenten `/ruis capture`, a Közös modulokhoz a kijelölt közös forráson. Követőn `/ruis apply`, majd a jelzett `/reload`. A karakter saját mentése `/ruis save`; reload/logout írja a WoW SavedVariables fájlba. A régi mentéseket nem kell törölni.

## 0.4.17-RC1: külön preferencesV3 és horgonyazonosság

MRC beta100 `bossPanel.summaryButton`; GearLens `characterScore`, `gsCompatibility`, `talentEditor`; Carbonite beta30 Spellbook `language`, `compact`, `width`, `height`, `rememberSearch`, `scope`, `sort`. A beta30-ban nincs külön Spellbook enabled/scale preferencia. A player és Pet mover a Revisited módját követi, a generikus ElvUI út nem írhatja át OFF mellett. Saját keresés/lap/kategória, raidterv és aktív művelet nem másolódik.

A hiányzó teljes új generáció régi sablonban no-op; az új false érték megmarad. Az MCR_Items/MCR_Nodes és a kilenc Raid Fails LoD modul engedélyezési állapota is kezelhető a külön opt-in aktiválással. A RUIS saját ablakhelye csak a karakter mentésébe kerül.

A `anchorIdentityV1` a gyermek WA pozícióbejegyzésével együtt utazik filter, projekció, transfer és tárolás során. UID-ütközés, hiányzó vagy körkörös horgony esetén nincs találgatott alkalmazás. Az aura UID/parent-tagsága, scriptje és triggerje nem változik; protected checkpointot import/login nem ír felül. Új mezőkhöz friss feloldott source capture kell, a TOC változása után teljes kliensrestarttal.

Offline ellenőrzés: eredeti 0.4.12 negatív reprodukció, valós PLAYER_LOGOUT handler, tárolási gráf, friss Lua VM visszatöltése, mindkét talent és Saját/Közös/Szerepkör mód, export/import, hibás értékek és késői tranzakcióhiba utáni rollback. Ez nem élő kliens-, secure frame-, render- vagy lemezírási próba. Élő telepítés és WTF-módosítás nem történt.
