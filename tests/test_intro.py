import importlib.util
from pathlib import Path
import unittest

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location("decode_intro",ROOT/"tools/decode-intro.py")
intro=importlib.util.module_from_spec(spec)
spec.loader.exec_module(intro)

class IntroTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original=(ROOT/"original/Defjam_RSI-MegademoIntro").read_bytes()
        cls.first,cls.payload=intro.decode(cls.original)
    def test_hashes(self):
        self.assertEqual(intro.sha(self.original),intro.ORIGINAL_SHA)
        self.assertEqual(intro.sha(self.first),intro.STAGE1_SHA)
        self.assertEqual(intro.sha(self.payload),intro.PAYLOAD_SHA)
        self.assertEqual(len(self.payload),0x3f100)
    def test_changed_original_rejected(self):
        with self.assertRaises(ValueError):
            intro.decode(self.original[:-1]+bytes([self.original[-1]^1]))
    def test_exact_assets(self):
        for name,data in intro.assets_from(self.payload).items():
            self.assertEqual((ROOT/"assets"/name).read_bytes(),data,name)
    def test_all_three_images(self):
        palettes=[]
        for i in range(1,4):
            planes,palette=intro.decode_ilbm((ROOT/f"assets/display/picture-{i}.ilbm").read_bytes())
            self.assertEqual(len(planes),3*320*256//8)
            palettes.append(palette)
        self.assertTrue(all(x==palettes[0] for x in palettes))
    def test_sprite_layout(self):
        self.assertEqual(8*(4*68+4),0x8a0)
        self.assertEqual(32*2,64)
    def test_sprite_orbit_vertical_controls(self):
        # The first orbit table is the raster Y coordinate despite its historical name.
        vertical=(ROOT/"assets/display/orbit-x.bin").read_bytes()
        self.assertEqual((min(vertical),max(vertical)),(40,240))
        wraps=0
        for phase in range(256):
            positions=sorted(vertical[(phase+8*i)%256] for i in range(32))
            for i,y in enumerate(positions):
                stop=y+16
                ctl=((stop&255)<<8)|((stop>>8)<<1)
                decoded_stop=(ctl>>8)|((ctl&2)<<7)
                self.assertEqual(decoded_stop,y+16)
                wraps+=stop==256
                if i+8<len(positions):
                    self.assertGreaterEqual(positions[i+8]-y,17)
        self.assertEqual(wraps,32)
