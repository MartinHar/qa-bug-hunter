import os, sys
sys.path.insert(0, os.environ.get("QA_TARGET") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
import unittest
from basket import line_total


class LineTotal(unittest.TestCase):
    def test_control_one(self):
        self.assertEqual(line_total(250, 1), 250)

    def test_bug_zero_is_refused(self):
        with self.assertRaises(ValueError):
            line_total(250, 0)


if __name__ == "__main__":
    unittest.main()
