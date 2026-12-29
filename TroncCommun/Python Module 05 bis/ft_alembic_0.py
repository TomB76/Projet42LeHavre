"""Reach elements.py at the project root with an import statement."""

import elements


def main() -> None:
    """Show that the root elements module is reachable."""
    print("=== Alembic 0 ===")
    print("Using: 'import ...' structure to access elements.py")
    print(f"Testing create_fire: {elements.create_fire()}")


if __name__ == "__main__":
    main()
