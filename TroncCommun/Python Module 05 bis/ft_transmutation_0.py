"""Transmute lead into gold through the transmutation recipes."""

import alchemy.transmutation.recipes


def main() -> None:
    """Call lead_to_gold through the directly imported recipes module."""
    print("=== Transmutation 0 ===")
    print("Using file alchemy/transmutation/recipes.py directly")
    print(
        "Testing lead to gold: "
        f"{alchemy.transmutation.recipes.lead_to_gold()}"
    )


if __name__ == "__main__":
    main()
