"""Inspect the laboratory environment and keep it sealed from the outside."""

import os
import site
import sys


def is_virtual_environment() -> bool:
    """Return True when the interpreter runs inside a virtual environment."""
    return sys.prefix != sys.base_prefix


def environment_name() -> str:
    """Return the name of the active virtual environment."""
    return os.path.basename(os.path.normpath(sys.prefix))


def active_site_packages() -> str:
    """Return the active interpreter's site-packages directory."""
    paths: list[str] = site.getsitepackages()
    if paths:
        return paths[0]
    if os.name == "nt":
        return os.path.join(sys.prefix, "Lib", "site-packages")
    tag: str = f"python{sys.version_info.major}.{sys.version_info.minor}"
    return os.path.join(sys.prefix, "lib", tag, "site-packages")


def display_open_laboratory() -> None:
    """Show the global environment and explain how to seal it."""
    print("LABORATORY STATUS: You are working in the open")
    print()
    print(f"Current Python: {sys.executable}")
    print("Virtual Environment: None detected")
    print()
    print("WARNING: You are in the global environment!")
    print("Every reagent you install here leaks into the whole system.")
    print()
    print("To seal the laboratory, run:")
    print("python3 -m venv lab_env")
    print("source lab_env/bin/activate # On Unix")
    print("lab_env\\Scripts\\activate # On Windows")
    print()
    print("Then run this program again.")


def display_sealed_laboratory() -> None:
    """Show the isolated environment and its package locations."""
    print("LABORATORY STATUS: The laboratory is sealed")
    print()
    print(f"Current Python: {sys.executable}")
    print(f"Virtual Environment: {environment_name()}")
    print(f"Environment Path: {sys.prefix}")
    print()
    print("SUCCESS: You are working in an isolated environment!")
    print("Safe to install reagents without affecting")
    print("the global system.")
    print()
    print("Reagent installation path:")
    print(active_site_packages())


def main() -> None:
    """Detect the environment and print the matching laboratory status."""
    if is_virtual_environment():
        display_sealed_laboratory()
    else:
        display_open_laboratory()


if __name__ == "__main__":
    main()
