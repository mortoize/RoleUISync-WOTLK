# 0.4.12 beta – felmérés, terv és megvalósítás

Dátum: 2026-11-29. Kanonikus forrás: Development/RoleUISync/Source.
Az elemzés az aktuális saját addonforrásokat és az eredeti WotLK 3.3.5a
ElvUI-forkot használta. Nem történt játékvezérlés, élő telepítés vagy WTF-írás.

## Talált okok

1. A Modulok lap minden statikus definíciót kirajzolt, telepítéstől függetlenül.
   Az aktiválás név szerinti lekérdezésére és régi tárolt listára támaszkodott.
   A telepített, kikapcsolt és be nem töltött állapot nem volt világosan külön.
2. A Core.resolve a saját mentésből indult. OFF esetén az addonaktiválási blokkot
   nem vette ki, a közvetlen visszaállítás pedig ezt az ágat eleve megkerülte.
   A változatlan 0.4.11 Core.lua reprodukálja az OFF melletti visszajátszást.
3. Az új natív moverek és megjelenítések hiányoztak a 0.4.9-kori mezőlistákból.
   Az általános ElvUI-profil moveradatai ráadásul más szinkronmód alatt is felülírhatták
   az addon saját pozícióit. Egy korábban létrehozott célprofil is lehet elavult.
4. A történeti teszt még az eltávolított Carbonite addonmappát várta. A jelenlegi
   Revisited csomag ugyanazt a natív ablakkezelést integrálja saját Legacy engine-jével.
5. Az oldalak lapos kezelőfelülete nem mutatta elég világosan a funkciócsoportokat;
   a natív szerkesztőknek nem volt tartós, poolbiztos aktív fókuszjelzése.

## Megvalósított terv

- Addons.lua: eredeti GetNumAddOns/GetAddOnInfo(index) leltár, telepített szolgáltató
  kiválasztása, mai/legacy Carbonite alternatíva és Visual Plan importshim szűrése.
  Aktiválás csak opt-in módban, valóban telepített, ismert néven történik. A RoleUISync,
  ElvUI és az engedélyezve maradó addonok kötelező függősége megmarad. A hiányzó
  függőséget nem próbálja telepíteni vagy bekapcsolni. Ez a feladat nem telepítő.
- Display.lua: opcionális, típusellenőrzött layoutblokk az érintett meglévő
  adaptereken; a régi modulazonosítók és választott szinkronmódok megmaradtak.
  Csak új capture állítja elő az új mezőket; régi, layout nélküli etalon no-op ezekre.
- A generikus ElvUI-profil az alkalmazás előtti tényleges helyi addon-movereket őrzi
  meg. Ezután a dedikált adapter a saját/közös/szerepkörös forrást alkalmazza.
  A régi célprofilban lévő elavult mover nem új tulajdonosi bizonyíték.
- Arany, mouse-transparent szakaszkeretek: automatikus alkalmazás, két szerepetalon,
  közös forrás, műveletek, karakterek/modulok, recovery, transfer és napló.
  Az anonim listák/cellák nem kaptak külön arany dobozt.
- Az egysoros és többsoros szerkesztő natív input marad. Fókuszkor kék keret és
  támogatott SetBlinkSpeed(.5); blur/hide/disable/pool során eredeti RGBA/blink
  visszaállítás. Hover/native restyle nem tünteti el az aktív jelzést.

## Aktuális megjelenítési leltár

| Addon | Újonnan felvett mezők | Pozíciógazda |
| --- | --- | --- |
| Raid Cooldowns | Raid Tools sor/scale/gap és kezelési alapértékek; Composition/launcher és 12 egérkötés; Healer Mana; Combat Time | 7 MRC mover: Tools/Buff Watch, Composition, Visual Plan, Healer Mana, Combat Time, PallyPower, Management |
| Auctions | Közös launcher, társablak automatikus csatolás és külön recipes/guide/disenchant választás; saját bag launcher láthatósága | 5 natív auction/launcher/recipes/guide/disenchant mover |
| GuildDKP | Új management/operations/launcher pozíciók; korábbi kompatibilis ablakpozíciók megtartva | 7 GuildDKP mover |
| GearLens | ui.attached és ui.launcherEnabled; a régi nyelvmodul kijelzett neve most GearLens megjelenítés | 2 GearLens mover |
| Carbonite Revisited | listPageSize, Social pals/punks/comm/friends/who/guild/chat/raid W/H méretek | Saját natív ablakkezelő és 1 launcher mover |
| Raid Fails | uiWidth/uiHeight és compactLayoutVersion | Saját karakterhelyi review geometria |
| GRM | A mai launcher meglévő minimapAngle/minimap mezői már a korábbi adapterben szerepeltek | Meglévő saját ablak/minimap mentés |
| DeathRollMate, InspectData, PlayerAlias | Az aktuális támogatott megjelenítési mezők meglévő adaptere megmaradt | Meglévő adapterek |

Összesen 22 explicit natív movernév. A pontos aktuális referencia-verziókat és
forráshasheket a CURRENT_SYNC_RESULTS.json rögzíti.

## Megőrzött határok

Nem másolódik raid-/premade-/Visual Plan tartalom, meghívási session/queue,
DKP-/loot-/bankadat, személyes DE-szabály, készlet, GearLens tárgy/class/spec szűrő
vagy advice profil. A Social méretekhez csak W/H kerül át; a nem szereplő céloldali
tabok megmaradnak. A meglévő karaktertulajdonosi szűrés és protected WA checkpoint
változatlan. Az addonfüggőségek, SavedVariables-nevek, RUI1 export és séma1 megmaradtak.
Az alkalmazott geometria szükség szerint reload után jelenik meg; a RUIS nem
veszi át a dock, secure frame vagy a natív mover futó kezelését.

## Ellenőrzés és használat

Az új suite eredeti 0.4.11-es reprodukciót, indexed addon API-t, dependency/OFF
védelmet, tényleges current addon store-okat, export/import/follower/rollback,
Own/Common/Role módokat, Social méreteket és natív skin/pool/fókusz életciklust vizsgál.
A kapcsolódó regresszió az aktuális Revisited engine-t és régi személyes adatot
csak olvasva futtatja. Két eredeti-Carbonite eset kihagyott, mert az addon már nincs
telepítve; ez nem a Revisited-kód kihagyása. Aktuális számok és futási naplók a JSON-ban.
Az elrendezési képek fixture-ből rajzolt előnézetek, nem WoW-képernyőképek.
Natív C render/kurzor/egér, secure/taint és élő addonállapot még külön klienspróba.

Az új mezőkhöz az érintett feloldott etalonon/talenten `/ruis capture`, majd
a követőn `/ruis apply` és a kért `/reload`. A Common mezőket a kijelölt közös
forráson kell menteni. Régi mentés vagy WTF törlése nem kell.
