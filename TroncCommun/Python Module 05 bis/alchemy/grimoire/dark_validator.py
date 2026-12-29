"""Validate dark spell ingredients against the dark spellbook."""

from .dark_spellbook import dark_spell_allowed_ingredients


def dark_validate_ingredients(ingredients: str) -> str:
    """Return the ingredients followed by VALID or INVALID."""
    allowed: list[str] = dark_spell_allowed_ingredients()
    lowered: str = ingredients.lower()
    valid: bool = any(item in lowered for item in allowed)
    status: str = "VALID" if valid else "INVALID"
    return f"{ingredients} - {status}"
