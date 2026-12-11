import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "worker"))
from normalize import normalize_event


class NormalizeTests(unittest.TestCase):
    def setUp(self):
        self.event = {
            "event_id": "evt-001",
            "shipment_id": "LIVE-SHP01-000001",
            "shipper_id": "SHP01",
            "mode": "OCEAN",
            "event_type": "ARRIVED",
            "event_time": "2026-12-11T09:00:00+00:00",
            "carrier": "NWL",
            "origin": "CNNGB",
            "destination": "DEHAM",
            "trade_lane": "Asia-North Europe",
        }

    def normalize(self, event):
        return normalize_event(event, "2026-12-11T09:01:00Z", "2026-12-11T09:05:00Z")

    def test_ocean_event(self):
        row = self.normalize(self.event)
        self.assertEqual(row["shipper_id"], "SHP01")
        self.assertEqual(row["carrier_code"], "NWL")
        self.assertEqual(row["origin"], "CNNGB")
        self.assertTrue(row["ingested_at"].endswith("+00:00"))

    def test_v2_schema(self):
        event = dict(self.event)
        event["occurred_at"] = event.pop("event_time")
        event["carrier_code"] = event.pop("carrier")
        row = self.normalize(event)
        self.assertEqual(row["carrier_code"], "NWL")

    def test_other_shipper_filtered(self):
        event = dict(self.event, shipper_id="SHP02")
        self.assertIsNone(self.normalize(event))

    def test_air_filtered(self):
        event = dict(self.event, mode="AIR")
        self.assertIsNone(self.normalize(event))

    def test_wrong_lane_dead_letters(self):
        event = dict(self.event, origin="XXXX")
        with self.assertRaises(ValueError):
            self.normalize(event)

    def test_naive_timestamp_invalid(self):
        event = dict(self.event, event_time="2026-12-11T09:00:00")
        with self.assertRaises(ValueError):
            self.normalize(event)


if __name__ == "__main__":
    unittest.main()
