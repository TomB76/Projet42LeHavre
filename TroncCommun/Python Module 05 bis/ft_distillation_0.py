"""Brew potions by reaching alchemy/potions.py directly."""

from alchemy.potions import healing_potion, strength_potion


def main() -> None:
    """Show both potions produced by the distillation formulas."""
    print("=== Distillation 0 ===")
    print("Direct access to alchemy/potions.py")
    print(f"Testing strength_potion: {strength_potion()}")
    print(f"Testing healing_potion: {healing_potion()}")


if __name__ == "__main__":
    main()
