"""Load the declared reagents and report their installation status."""

import importlib

REAGENTS: list[tuple[str, str]] = [
    ("pandas", "Data manipulation"),
    ("numpy", "Numerical computation"),
]


def reagent_version(name: str) -> str | None:
    """Import a reagent and return its version, or None when missing."""
    try:
        module = importlib.import_module(name)
    except ImportError:
        return None
    return str(getattr(module, "__version__", "unknown"))


def show_install_instructions(missing: list[str]) -> None:
    """Print the pip and Poetry commands that install missing reagents."""
    names: str = " ".join(missing)
    print("Some reagents are missing from this environment.")
    print()
    print("Install all declared reagents with pip:")
    print("  pip install -r ex0/requirements.txt")
    print()
    print("Or install them with Poetry (from the ex0 directory):")
    print("  poetry install")
    print()
    print("Install only the missing reagents:")
    print(f"  pip install {names}")
    print(f"  poetry add {names}")
    print()
    print("Then run this program again.")


def main() -> None:
    """Check every declared reagent and explain how to install the rest."""
    print("REAGENT STATUS: Loading reagents...")
    print()
    print("Checking dependencies:")
    print()

    missing: list[str] = []
    for name, purpose in REAGENTS:
        version: str | None = reagent_version(name)
        if version is None:
            print(f"[MISSING] {name} - {purpose} unavailable")
            missing.append(name)
        else:
            print(f"[OK] {name} ({version}) - {purpose} ready")

    print()
    print("pip vs Poetry:")
    print(
        "  requirements.txt declares what to install; pip resolves it "
        "at install time."
    )
    print(
        "  pyproject.toml declares the same constraints, and Poetry pins "
        "the resolved"
    )
    print("  versions in poetry.lock so every install is identical.")
    print()

    if missing:
        show_install_instructions(missing)
    else:
        print("All reagents present and accounted for.")


if __name__ == "__main__":
    main()
