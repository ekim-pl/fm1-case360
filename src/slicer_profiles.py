"""Load slicer profiles for machine-specific 3MF exports."""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOME = Path.home()
KINDS = ("machine", "process", "filament")
DEFAULTS = {
    "backends": {
        "orca": {
            "executable": "OrcaSlicer",
            "config": str(HOME / ".config/OrcaSlicer"),
        },
        "anycubic": {
            "executable": "AnycubicSlicerNext",
            "config": str(HOME / ".config/AnycubicSlicerNext"),
            "system_profiles": "/usr/share/AnycubicSlicerNext/resources/profiles",
        },
        "snapmaker": {
            "executable": "Snapmaker_Orca",
            "config": str(HOME / ".config/Snapmaker_Orca"),
        },
    },
}


def configuration():
    path = Path(os.environ.get("FM1_CASE360_CONFIG", ROOT / ".local-config.json")).expanduser()
    if not path.exists():
        return DEFAULTS
    value = json.loads(path.read_text(encoding="utf-8"))
    result = dict(DEFAULTS)
    result["backends"] = {
        name: {**backend, **value.get("backends", {}).get(name, {})}
        for name, backend in DEFAULTS["backends"].items()
    }
    return result


def discover(backend, kind):
    config = Path(backend["config"]).expanduser()
    roots = [config / "user", config / "system", config / "ota" / "profiles"]
    if backend.get("system_profiles"):
        roots.append(Path(backend["system_profiles"]).expanduser())
    return [
        path for root in roots if root.is_dir()
        for path in root.rglob("*.json") if kind in path.parts
    ]


def resolve_profile(path, backend, kind):
    """Flatten profile inheritance and fail on missing or ambiguous parents."""
    if kind not in KINDS:
        raise ValueError(f"Unknown slicer profile kind: {kind}")
    source = Path(path).expanduser().resolve(strict=True)
    if source.suffix.lower() != ".json":
        raise ValueError("Profiles must be JSON files")

    def load(current, seen):
        current = current.resolve(strict=True)
        if current in seen:
            raise ValueError(f"Profile inheritance cycle: {current.name}")
        obj = json.loads(current.read_text(encoding="utf-8-sig"))
        if not isinstance(obj, dict):
            raise ValueError(f"Invalid profile object: {current}")
        parent = obj.get("inherits") or ""
        if not isinstance(parent, str):
            raise ValueError(f"Unsupported inheritance in {current}")
        merged, chain = {}, []
        if parent:
            candidates = [p for p in discover(backend, kind) if p.stem == parent]
            candidates = [p.resolve() for p in candidates if p.resolve() != current]
            same_dir = [p for p in candidates if p.parent == current.parent]
            pool = same_dir
            if not pool:
                kind_root = next((p for p in current.parents if p.name == kind), None)
                if kind_root:
                    pool = [p for p in candidates if p.is_relative_to(kind_root)]
            if not pool:
                config = Path(backend["config"]).expanduser()
                account_root = None
                try:
                    relative = current.relative_to(config / "user")
                    account_root = config / "user" / relative.parts[0]
                except ValueError:
                    pass
                roots = ([account_root] if account_root else []) + [
                    config / "system", config / "ota" / "profiles"
                ]
                if backend.get("system_profiles"):
                    roots.append(Path(backend["system_profiles"]).expanduser())
                roots.append(config / "user")
                for root in roots:
                    pool = [p for p in candidates if p.is_relative_to(root)]
                    if pool:
                        break
            unique = list(dict.fromkeys(pool))
            if len(unique) != 1:
                raise ValueError(
                    f"Parent {parent!r} of {current.name} has {len(unique)} matches; "
                    "provide a complete exported profile"
                )
            merged, chain = load(unique[0], seen | {current})
        merged.update(obj)
        merged["inherits"] = ""
        return merged, chain + [str(current)]

    return load(source, set())
