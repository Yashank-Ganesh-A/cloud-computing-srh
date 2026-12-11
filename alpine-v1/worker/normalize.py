"""Normalize and validate Alpine Outdoor shipment events using only the standard library."""
from datetime import datetime, timezone

ALLOWED_LANES = {
    ("NLRTM", "USHOU"),
    ("KRPUS", "USLGB"),
    ("CNNGB", "DEHAM"),
    ("GBFXT", "CNSHA"),
}


def utc_iso(value):
    dt = datetime.fromisoformat(str(value).replace("Z", "+00:00"))
    if dt.tzinfo is None:
        raise ValueError("timestamps must include a timezone")
    return dt.astimezone(timezone.utc).isoformat()


def normalize_event(event, published_at, ingested_at):
    """Return one BigQuery row, None for another shipper/mode, or raise on bad Alpine data."""
    if not isinstance(event, dict):
        raise ValueError("event must be a JSON object")
    if event.get("shipper_id") != "SHP01" or event.get("mode") != "OCEAN":
        return None

    origin = event.get("origin")
    destination = event.get("destination")
    if (origin, destination) not in ALLOWED_LANES:
        raise ValueError("unknown Alpine Outdoor ocean lane")

    event_time = event.get("event_time") or event.get("occurred_at")
    carrier = event.get("carrier") or event.get("carrier_code")
    for field in ("event_id", "shipment_id", "event_type"):
        if not isinstance(event.get(field), str) or not event[field].strip():
            raise ValueError("missing " + field)
    if not isinstance(carrier, str) or not carrier.strip():
        raise ValueError("missing carrier code")
    if not event_time:
        raise ValueError("missing event timestamp")

    return {
        "event_id": event["event_id"],
        "shipment_id": event["shipment_id"],
        "shipper_id": "SHP01",
        "mode": "OCEAN",
        "event_type": event["event_type"],
        "event_time": utc_iso(event_time),
        "published_at": utc_iso(published_at),
        "ingested_at": utc_iso(ingested_at),
        "carrier_code": carrier,
        "origin": origin,
        "destination": destination,
        "trade_lane": str(event.get("trade_lane") or ""),
    }
