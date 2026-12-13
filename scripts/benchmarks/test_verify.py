"""Negative controls for Star reports and the native allocation checks."""

import io
import tempfile
import unittest
from contextlib import redirect_stdout
from copy import deepcopy
from pathlib import Path

import smoke_apps
import verify


def measurement(units):
    return {
        "size": units, "x": units, "sizes": {"units": units, "work": str(units)},
        "failed": None, "runs": 2, "warmup_runs": 1,
        "metrics": {
            "allocs": {"values": [10 * units] * 2},
            "alloc_bytes": {"values": [100 * units] * 2},
        },
    }


def report():
    return {
        "schema": "roc-star-bench/0", "debug_info": True, "instrumented": False,
        "workloads": [{
            "name": "sample", "kind": "workload",
            "max_growth": {"declared": "Linear", "judged": True, "over": False},
            "cases": [measurement(n) for n in (2, 4, 8)],
        }],
    }


class VerifyBench(unittest.TestCase):
    def setUp(self):
        self.expected = verify.observations(report(), smoke=False)

    def test_cli_pdf_must_match_star_even_at_the_same_length(self):
        with tempfile.TemporaryDirectory() as directory:
            pdf = Path(directory) / "sample.pdf"
            work = "0/0/15/13772159495188132877"
            pdf.write_bytes(b'%PDF-2.0\n%%EOF\n')
            self.assertEqual(smoke_apps.check_pdf(pdf, work), 15)
            pdf.write_bytes(b'%PDF-1.7\n%%EOF\n')
            with self.assertRaisesRegex(ValueError, "differs"):
                smoke_apps.check_pdf(pdf, work)

    def test_smoke_requires_execution_but_does_not_compare_costs(self):
        sample = report()
        case = measurement(2)
        case.pop("metrics")
        sample["workloads"][0]["cases"] = [case]
        actual = verify.observations(sample, smoke=True)
        verify.verify(actual, self.expected, smoke=True)
        for field, value in (("failed", "timeout"), ("runs", 0), ("warmup_runs", 0)):
            with self.subTest(field), self.assertRaises(ValueError):
                sample["workloads"][0]["cases"] = [{**case, field: value}]
                verify.observations(sample, smoke=True)

    def test_require_distinct_sizes_and_unique_workload_names(self):
        for scales in ((2, 8), (2, 2, 8), (8, 4, 2), (3, 5, 6)):
            with self.subTest(scales), self.assertRaisesRegex(ValueError, "scales"):
                sample = report()
                sample["workloads"][0]["cases"] = [measurement(n) for n in scales]
                verify.observations(sample, smoke=False)
        sample = report()
        sample["workloads"] *= 2
        with self.assertRaisesRegex(ValueError, "duplicate"):
            verify.observations(sample, smoke=False)

    def test_reject_incomplete_inventory_and_changed_work(self):
        for change in ("missing", "size", "work", "growth"):
            actual = deepcopy(self.expected)
            if change == "missing":
                actual.clear()
            elif change == "size":
                actual["sample"]["cases"].pop()
            elif change == "work":
                actual["sample"]["cases"][0]["work"] = "another result"
            else:
                actual["sample"]["growth"] = "NLogN"
            with self.subTest(change), self.assertRaises(ValueError):
                verify.verify(actual, self.expected, smoke=False)

    def test_excess_cost_and_byte_headroom(self):
        actual = deepcopy(self.expected)
        case = actual["sample"]["cases"][1]
        case["alloc_bytes"] = 440
        verify.verify(actual, self.expected, smoke=False)
        for field, value in (("alloc_bytes", 441), ("allocs", 41)):
            with self.subTest(field), self.assertRaises(ValueError):
                case["alloc_bytes"] = 440
                case[field] = value
                verify.verify(actual, self.expected, smoke=False)

    def test_reject_growth_even_within_recorded_ceilings(self):
        for metric in ("allocs", "alloc_bytes"):
            sample = report()
            workload = sample["workloads"][0]
            workload["max_growth"].update(judged=False, note="noisy fit")
            workload["cases"][-1]["metrics"][metric]["values"] = [6400] * 2
            with redirect_stdout(io.StringIO()):
                actual = verify.observations(sample, smoke=False)
            with self.subTest(metric), self.assertRaisesRegex(ValueError, "grew faster"):
                verify.verify(actual, actual, smoke=False)

    def test_reject_inconsistent_allocations_and_failed_fits(self):
        sample = report()
        sample["workloads"][0]["cases"][0]["metrics"]["allocs"]["values"][0] += 1
        with self.assertRaisesRegex(ValueError, "inconsistent"):
            verify.observations(sample, smoke=False)
        sample = report()
        sample["workloads"][0]["max_growth"]["over"] = True
        with self.assertRaisesRegex(ValueError, "growth limit"):
            verify.observations(sample, smoke=False)
