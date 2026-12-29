"""Validate light spell ingredients against the light spellbook."""


def validate_ingredients(ingredients: str) -> str:
    """Return the ingredients followed by VALID or INVALID."""
    # Imported here on purpose: a top-level import would create a cycle.
    from .light_spellbook import light_spell_allowed_ingredients

    allowed: list[str] = light_spell_allowed_ingredients()
    lowered: str = ingredients.lower()
    valid: bool = any(item in lowered for item in allowed)
    status: str = "VALID" if valid else "INVALID"
    return f"{ingredients} - {status}"
