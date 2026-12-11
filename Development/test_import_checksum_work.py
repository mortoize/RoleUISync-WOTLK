"""P01: checksum work with the real Transfer codec and independent Adler32."""
import unittest
import zlib

from lupa.lua51 import LuaRuntime, LuaError
from capture_work_fixture import source


def wire(payload, suffix="", leading="", uppercase=False):
    checksum = f"{zlib.adler32(payload.encode('utf-8')):08x}"
    if uppercase:
        checksum = checksum.upper()
    return leading + "RUI1:" + checksum + ":" + payload + suffix


class ImportChecksumWorkTests(unittest.TestCase):
    def vm(self):
        vm = LuaRuntime(unpack_returned_tuples=True)
        vm.execute("NS={};SlashCmdList={}")
        load = vm.eval('function(s,n)return assert(loadstring(s,n))("RoleUISync",NS)end')
        load(source("Util.lua"), "@Util.lua")
        load(source("Transfer.lua"), "@Transfer.lua")
        vm.execute('''ByteCalls=0;local byte=string.byte
          string.byte=function(...)ByteCalls=ByteCalls+1;return byte(...)end''')
        return vm

    def decode(self, vm, value):
        return vm.globals().NS.Transfer.decode(value)

    def test_valid_payload_checks_each_byte_once(self):
        for label, payload, expected in [
            ("ordinary", "S5:hello", "hello"),
            ("utf8", "S7:árvíz", "árvíz"),
            ("meaningful_trailing_space", "S5:tail ", "tail "),
        ]:
            with self.subTest(case=label):
                vm = self.vm()
                self.assertEqual(expected, self.decode(vm, wire(payload)))
                self.assertEqual(len(payload.encode()), vm.globals().ByteCalls)

    def test_pasted_whitespace_rechecks_the_changed_payload(self):
        vm = self.vm()
        payload = "S5:hello"
        self.assertEqual("hello", self.decode(vm, wire(payload, suffix=" \n\t", leading=" \n")))
        self.assertEqual(2 * len(payload.encode()) + 3, vm.globals().ByteCalls)

    def test_uppercase_checksum_and_leading_space_keep_payload(self):
        vm = self.vm()
        payload = "S5:hello"
        self.assertEqual("hello", self.decode(vm, wire(payload, leading="\t ", uppercase=True)))
        self.assertEqual(len(payload), vm.globals().ByteCalls)

    def test_tampered_checksum_and_trailing_tokens_are_rejected(self):
        for label, value, message in [
            ("bad_checksum", "RUI1:00000000:S5:hello", "Invalid Role UI Sync code or checksum."),
            ("bad_header", "RUI2:12345678:S5:hello", "Invalid Role UI Sync code or checksum."),
            ("trailing_token", wire("S1:xT"), "Trailing import data."),
            ("truncated", wire("S5:x"), "Truncated import."),
            ("duplicate_key", wire("M2:S1:aTS1:aF"), "Duplicate import key."),
        ]:
            with self.subTest(case=label):
                vm = self.vm()
                with self.assertRaises(LuaError) as error:
                    self.decode(vm, value)
                self.assertIn(message, str(error.exception))

    def test_size_guard_precedes_checksum_work(self):
        vm = self.vm()
        with self.assertRaises(LuaError) as error:
            self.decode(vm, "x" * (8 * 1024 * 1024 + 65))
        self.assertIn("Invalid import size.", str(error.exception))
        self.assertEqual(0, vm.globals().ByteCalls)

    def test_depth_and_declared_node_limits_are_preserved(self):
        vm = self.vm()
        accepted = "M1:S1:a" * 64 + "T"
        # RUIS uses an entry count, with no trailing map delimiter.
        value = self.decode(vm, wire(accepted))
        for _ in range(64):
            value = value["a"]
        self.assertTrue(value)
        for label, payload, message in [
            ("over_depth", "M1:S1:a" * 65 + "T", "Import is too large or too deep."),
            ("over_nodes", "M1000001:", "Too many table entries."),
        ]:
            with self.subTest(case=label):
                with self.assertRaises(LuaError) as error:
                    self.decode(self.vm(), wire(payload))
                self.assertIn(message, str(error.exception))


if __name__ == "__main__":
    unittest.main(verbosity=2)
