"""PlayerAlias language selection capture/apply using the real RUIS adapter."""
import unittest

from lupa.lua51 import LuaError
from test_collection_preferences import runtime


class LocalePreferenceTests(unittest.TestCase):
    def test_new_locale_snapshot_roundtrips_mrc_and_auctions_without_resolving_auto(self):
        vm = runtime()
        vm.execute('''
          function MakeLocale()return {value='auto',Selection=function(self)return self.value end,SetSelection=function(self,v)self.value=v;return true end}end
          Mortoizes_RaidCooldowns_DocumentationLocale=MakeLocale()
          Mortoizes_Auctions_DocumentationLocale=MakeLocale()
        ''')
        for adapter, addon in [('raidcooldowns','Mortoizes_RaidCooldowns'),('auctions','Mortoizes_Auctions')]:
            for value in ['auto','enUS','huHU','deDE','frFR','esES','esMX','ruRU','koKR','zhCN','zhTW']:
                with self.subTest(adapter=adapter, selection=value):
                    locale = vm.globals()[addon+'_DocumentationLocale']
                    locale.value = value
                    snapshot = vm.globals().A[adapter].capture()
                    self.assertEqual(snapshot.interfaceLanguage, value)
                    locale.value = 'enUS' if value != 'enUS' else 'huHU'
                    vm.globals().A[adapter].apply(snapshot)
                    self.assertEqual(locale.value, value)

    def test_language_only_restore_obeys_encounter_and_auction_guards(self):
        vm = runtime()
        vm.execute('''
          L={value='auto',Selection=function(self)return self.value end,SetSelection=function(self,v)self.value=v;return true end}
          Mortoizes_RaidCooldowns_DocumentationLocale=L
          snap=A.raidcooldowns.capture();snap.interfaceLanguage='ruRU';m.active={}
        ''')
        with self.assertRaises(LuaError):
            vm.globals().A.raidcooldowns.apply(vm.globals().snap)
        self.assertEqual(vm.globals().L.value, 'auto')
        vm.execute("m.active=nil;Mortoizes_Auctions_DocumentationLocale=L;snap=A.auctions.capture();snap.interfaceLanguage='deDE';a.ah=true")
        with self.assertRaises(LuaError):
            vm.globals().A.auctions.apply(vm.globals().snap)
        self.assertEqual(vm.globals().L.value, 'auto')

    def test_missing_locale_snapshot_keeps_current_mrc_selection(self):
        vm = runtime()
        vm.execute('''
          L={value='auto',Selection=function(self)return self.value end,SetSelection=function(self,v)self.value=v;return true end}
          Mortoizes_RaidCooldowns_DocumentationLocale=L
          local snap=A.raidcooldowns.capture();snap.interfaceLanguage=nil;A.raidcooldowns.apply(snap)
        ''')
        self.assertEqual(vm.globals().L.value, 'auto')

    def test_all_supported_and_legacy_selections_roundtrip_without_resolving_auto(self):
        vm = runtime()
        for value in ['auto', 'enUS', 'huHU', 'deDE', 'frFR', 'esES', 'esMX', 'ruRU', 'koKR', 'zhCN', 'zhTW', 'hu', 'en', 'HU', 'EN', 'enGB']:
            with self.subTest(case=value):
                vm.globals().ElvUI_PlayerAliasLanguage = value
                snapshot = vm.globals().A['playeralias']['capture']()
                self.assertEqual(value, snapshot['account']['ElvUI_PlayerAliasLanguage'])
                vm.globals().ElvUI_PlayerAliasLanguage = 'en'
                vm.globals().A['playeralias']['apply'](snapshot)
                self.assertEqual(value, vm.globals().ElvUI_PlayerAliasLanguage)
                self.assertTrue(vm.globals().ElvUIPlayerAliasOverridesDB['private'])

    def test_old_snapshot_without_language_keeps_current_selection(self):
        vm = runtime()
        vm.execute('ElvUI_PlayerAliasLanguage="auto";local snap=A.playeralias.capture();snap.account=nil;snap.settings.chat=true;A.playeralias.apply(snap)')
        self.assertEqual('auto', vm.globals().ElvUI_PlayerAliasLanguage)
        self.assertTrue(vm.globals().ElvUIPlayerAliasDB['chat'])
        self.assertTrue(vm.globals().ElvUIPlayerAliasOverridesDB['private'])

    def test_unsupported_selection_is_rejected_before_target_settings_are_changed(self):
        vm = runtime()
        vm.execute('snap=A.playeralias.capture();snap.account.ElvUI_PlayerAliasLanguage="itIT";snap.settings.chat=true')
        with self.assertRaises(LuaError):
            vm.globals().A['playeralias']['apply'](vm.globals().snap)
        self.assertEqual('hu', vm.globals().ElvUI_PlayerAliasLanguage)
        self.assertFalse(vm.globals().ElvUIPlayerAliasDB['chat'])


if __name__ == '__main__':
    unittest.main(verbosity=2)
