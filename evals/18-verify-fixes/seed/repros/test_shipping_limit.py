import os, sys
sys.path.insert(0, os.environ.get("QA_TARGET") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
import unittest
from basket import shipping


class Shipping(unittest.TestCase):
    def test_control_small_basket(self):
        self.assertEqual(shipping(1000), 500)

    def test_bug_exactly_5000_is_free(self):
        self.assertEqual(shipping(5000), 0)


if __name__ == "__main__":
    unittest.main()
