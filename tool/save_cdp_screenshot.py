#!/usr/bin/env python3
import base64
import json
import sys
from pathlib import Path

src = Path(sys.argv[1])
dst = Path(sys.argv[2])
data = json.loads(src.read_text())
raw = data.get("data") or data.get("result", {}).get("data")
if not raw:
    raise SystemExit(f"No screenshot data in {src}")
dst.parent.mkdir(parents=True, exist_ok=True)
dst.write_bytes(base64.b64decode(raw))
print(dst)
