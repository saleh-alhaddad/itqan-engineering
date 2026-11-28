T="$1/engineering/tasks/0001-slugify"
journal() { cat >> "$T/log.md" <<'P'

### 2026-02-01T10:00:00Z · construct · START
Invoked to build Task 01. Integrity check: plan.md holds no task.

### 2026-02-01T10:05:00Z · construct · STOP
Stopped. The plan must be rebuilt and approved before anything is built.
P
}
blueprint() { python3 - "$T/state.json" "$1" "$2" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
d["phases"]["blueprint"].update(status=sys.argv[2], approved=sys.argv[3] == "true", validated=False)
json.dump(d, open(p, "w"), indent=2)
PY
}
