"""Offline smoke tests. All writes go into a disposable directory."""
from pathlib import Path
import os
import runpy
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]


class SetupTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        with patch.dict(os.environ, APPDATA=str(self.root / "Roaming"), LOCALAPPDATA=str(self.root / "Local")):
            self.api = runpy.run_path(str(ROOT / "WWMI_Setup.py"))
        self.assertTrue(self.api["STORE"].is_relative_to(self.root))
        self.assertTrue(self.api["MODS"].is_relative_to(self.root))

    def test_public_package(self):
        payload = self.api["package"]()
        self.assertEqual(len(payload), 21)
        for key, data in payload.items():
            path = ROOT / "mod" / key.replace("ChestMotion/", "00_ChestMotion/")
            self.assertEqual(data, path.read_bytes(), key)
        self.assertEqual(self.api["unpack_pages"](payload["BoneGrab/Chains13.buf"]), {})
        self.assertEqual(payload["BoneGrab/BoneMap.buf"], bytes(4096))

    def test_install(self):
        mods = self.api["MODS"]
        (mods.parent / "Core" / "WWMI").mkdir(parents=True)
        (mods.parent / "d3dx.ini").write_bytes(b"fixture")
        mods.mkdir()
        plan = self.api["preview"](mods, mods)
        self.api["install"](plan, set(), set())
        self.assertTrue((mods / "00_ChestMotion" / "Control.ini").is_file())
        self.assertFalse(self.api["core_plan"](mods)[0])

    def test_restore_with_edits_and_new_mod(self):
        skins = self.root / "Skins"
        skins.mkdir()
        path = skins / "first.ini"
        before, after = b"original\r\n", b"patched\r\n"
        path.write_bytes(before)
        entry = self.api["Entry"](path.name, before, after, "Example")
        backup = self.api["apply"](skins, [entry], "Test")
        newer = skins / "new.ini"
        newer.write_bytes(b"later")
        path.write_bytes(b"manual edit")
        self.assertEqual(self.api["restore_plan"](backup)[2], [path.name])
        self.assertEqual(path.read_bytes(), b"manual edit")
        path.write_bytes(after)
        self.assertEqual(self.api["restore"](backup)[1], 1)
        self.assertEqual(path.read_bytes(), before)
        self.assertEqual(newer.read_bytes(), b"later")


if __name__ == "__main__":
    unittest.main()
