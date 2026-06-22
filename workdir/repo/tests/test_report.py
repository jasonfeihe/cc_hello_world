import unittest
from src.report import build_summary, render_metric

class TestReport(unittest.TestCase):
    def test_build_summary(self):
        self.assertEqual(build_summary(2, 3), "sum=5; product=6")

    def test_render_metric(self):
        self.assertEqual(render_metric("latency", 12), "latency=12")

if __name__ == "__main__":
    unittest.main()
