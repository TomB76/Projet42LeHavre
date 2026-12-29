"""Reach the dark grimoire directly and let the circular import explode."""


def main() -> None:
    """Print the banner, then trigger the broken dark import."""
    print("=== Kaboom 1 ===")
    print("Access to alchemy/grimoire/dark_spellbook.py directly")
    print("Test import now - THIS WILL RAISE AN UNCAUGHT EXCEPTION")

    from alchemy.grimoire.dark_spellbook import dark_spell_record

    print(f"Testing dark spell: {dark_spell_record('Hex', 'bats')}")


if __name__ == "__main__":
    main()
