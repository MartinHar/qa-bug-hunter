import os, sys
sys.path.insert(0, os.environ.get("QA_TARGET") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
import unittest
from basket import label


class Label(unittest.TestCase):
    def test_control_short_name(self):
        self.assertEqual(label("Tea", 20), "Tea")

    def test_bug_cut_name_fits_the_limit(self):
        self.assertLessEqual(len(label("A very long product name", 10)), 10)


if __name__ == "__main__":
    unittest.main()
