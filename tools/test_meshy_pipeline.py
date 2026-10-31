#!/usr/bin/env python3
"""Offline checks for the Meshy pipeline. These tests never contact the network."""

import json
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import meshy_pipeline as pipe


class MeshyPipelineTest(unittest.TestCase):

    def test_texture_dry_run_does_not_touch_network(self):
        with mock.patch.object(pipe.urllib.request, "urlopen", side_effect=AssertionError("network")):
            self.assertEqual(pipe.main(["--textures"]), 0)

    def test_texture_execute_without_cap_refuses(self):
        with self.assertRaises(SystemExit):
            pipe.execute_textures(0, "secret")

    def test_seamless_texture_wraps(self):
        import numpy as np
        from PIL import Image
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "t.png"
            ramp = np.tile(np.linspace(0, 255, 300, dtype=np.float32), (300, 1))
            Image.fromarray(ramp.astype(np.uint8)).convert("RGB").save(path)
            pipe.make_seamless(path, 256)
            out = np.asarray(Image.open(path)).astype(np.float32)
            self.assertLess(abs(out[:, 0].mean() - out[:, -1].mean()), 6.0)

    def test_every_texture_has_a_unique_file(self):
        files = [pipe.texture_path(entry) for entry in pipe.TEXTURES]
        self.assertEqual(len(files), len(set(files)))
    def test_dry_run_does_not_touch_network(self):
        with mock.patch.object(pipe.urllib.request, "urlopen", side_effect=AssertionError("network")):
            code = pipe.main([])
        self.assertEqual(code, 0)

    def test_execute_without_cap_refuses(self):
        with mock.patch.object(pipe, "load_key", return_value="secret"):
            with self.assertRaises(SystemExit):
                pipe.execute(0, "secret")

    def test_execute_without_key_refuses(self):
        with mock.patch.dict(os.environ, {}, clear=True):
            with mock.patch.object(pipe, "KEY_FILE", Path("/tmp/does-not-exist-meshy.key")):
                self.assertEqual(pipe.load_key(), "")
        with self.assertRaises(SystemExit):
            pipe.execute(10, "")

    def test_key_inside_repo_is_rejected(self):
        inside = pipe.ROOT / "meshy.key"
        self.assertTrue(pipe.repo_contains(inside))

    def test_cached_prop_is_skipped(self):
        manifest = {"assets": {pipe.PROPS[0]["id"]: {"glb": "assets/meshy/downloads/tree_meadow.glb"}}}
        rows = pipe.plan(manifest)
        cached = [row for row in rows if row["id"] == pipe.PROPS[0]["id"]][0]
        self.assertEqual(cached["action"], "cached")
        self.assertEqual(cached["tasks"], 0)
        pending = [row for row in rows if row["tasks"]]
        self.assertEqual(len(pending), len(pipe.PROPS) - 1)

    def test_plan_prints_expected_task_count(self):
        rows = pipe.plan({"assets": {}})
        self.assertEqual(sum(row["tasks"] for row in rows), len(pipe.PROPS) * 2)


if __name__ == "__main__":
    unittest.main()
