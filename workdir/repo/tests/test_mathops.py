import unittest
from src.mathops import add, multiply

class TestMathOps(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(1, 2), 3)

    def test_multiply(self):
        self.assertEqual(multiply(3, 4), 12)

if __name__ == "__main__":
    unittest.main()
