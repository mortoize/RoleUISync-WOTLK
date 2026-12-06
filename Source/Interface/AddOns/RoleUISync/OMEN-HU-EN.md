# RoleUISync 0.4.2 — Omen3

Az Omen3 korábban nem szerepelt a támogatott RUIS-modulok között. Most külön Omen3 modul, alapértelmezetten ROLE módban menti a natív Omen3DB AceDB-profilt: ablakpozíció, méret, skála, sávok, betűk, színek, láthatósági szabályok és figyelmeztetések. COMMON és OFF mód is választható. Az élő threatadatokat nem másolja. A cél saját RoleUISync karakter/talent profiljába állít vissza; az Omen natív OnProfileChanged callbackje érvényesíti a változást.

Frissítés után Mortoize megfelelő talentjén oldd fel az etalont, ha zárolt, majd /ruis capture és /reload vagy kijelentkezés. Khamadore tank talentjén /ruis apply. A korábbi etalonban még nincs Omen snapshot, ezért új forrásmentés szükséges. Omen legyen betöltve a forráson és a célon. Az új modul alapmódja szerepkörönkénti, ezért a healer saját etalonból kaphat másik Omen-elrendezést.

English: Omen3 is now a dedicated module, defaulting to ROLE. It captures the native AceDB profile, including position, dimensions, scale and display/warning settings, and applies it through Omen's native profile callback. COMMON and OFF are supported. Runtime threat data is not copied. Unlock the source template if needed, /ruis capture on the source talent, persist with reload/logout, then /ruis apply on the follower. Old templates require a fresh source capture.

Offline validation uses the installed Omen 3.0.9 AceDB library and original SetAnchors/OnProfileChanged methods. Live-client rendering has not been tested.
