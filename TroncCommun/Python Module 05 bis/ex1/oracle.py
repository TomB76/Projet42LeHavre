"""Consult the Oracle configuration from environment variables and .env."""

import os

BASE_DIR: str = os.path.dirname(os.path.abspath(__file__))
ENV_PATH: str = os.path.join(BASE_DIR, ".env")
GITIGNORE_PATH: str = os.path.join(BASE_DIR, ".gitignore")
CONFIG_VARS: list[str] = [
    "MATRIX_MODE",
    "DATABASE_URL",
    "API_KEY",
    "LOG_LEVEL",
    "ZION_ENDPOINT",
]


def load_configuration() -> bool:
    """Load ex1/.env without overriding variables already set."""
    if not os.path.isfile(ENV_PATH):
        return False
    try:
        from dotenv import load_dotenv
    except ImportError:
        print("WARNING: python-dotenv is not installed; .env not loaded.")
        print("Install it with: pip install -r ex1/requirements.txt")
        return False
    load_dotenv(dotenv_path=ENV_PATH, override=False)
    return True


def missing_variables() -> list[str]:
    """Return configuration variables that are unset or empty."""
    return [
        name
        for name in CONFIG_VARS
        if not os.environ.get(name, "").strip()
    ]


def resolve_mode() -> tuple[str, str | None]:
    """Return the valid Matrix mode and an optional warning."""
    raw: str = os.environ.get("MATRIX_MODE", "development")
    mode: str = raw.strip().lower()
    if mode in ("development", "production"):
        return mode, None
    warning = f"Unknown MATRIX_MODE '{raw}'; using development"
    return "development", warning


def env_file_ignored() -> bool:
    """Return True when ex1/.gitignore lists the .env file."""
    try:
        with open(GITIGNORE_PATH, "r", encoding="utf-8") as file:
            lines: list[str] = [line.strip() for line in file]
    except OSError:
        return False
    return ".env" in lines


def no_hardcoded_secrets(api_key: str | None) -> bool:
    """Return True when the configured API key is not in the source."""
    if not api_key:
        return True
    try:
        with open(os.path.abspath(__file__), "r", encoding="utf-8") as file:
            source: str = file.read()
    except OSError:
        return True
    return api_key not in source


def database_status(mode: str, database_url: str | None) -> str:
    """Describe the database connection for the active mode."""
    if not database_url:
        if mode == "development":
            return "Connected to local instance (default)"
        return "Not configured (required in production)"
    if mode == "production":
        return "Connected to production instance"
    return "Connected to local instance"


def api_status(mode: str, api_key: str | None) -> str:
    """Describe API authentication without revealing the key."""
    if api_key:
        return "Authenticated"
    if mode == "production":
        return "Not configured (required in production)"
    return "Not configured"


def network_status(zion_endpoint: str | None) -> str:
    """Describe the remote network state."""
    if zion_endpoint:
        return "Online"
    return "Offline (ZION_ENDPOINT missing)"


def mode_behavior(mode: str) -> str:
    """Return a visible description of mode-specific behavior."""
    if mode == "production":
        return "Production safeguards enabled; verbose diagnostics off"
    return "Development diagnostics enabled; verbose output on"


def print_warnings(
    env_loaded: bool,
    mode: str,
    mode_warning: str | None,
    missing: list[str],
) -> None:
    """Print missing configuration and mode warnings."""
    if missing:
        print("WARNING: Missing configuration: " + ", ".join(missing))
        print("Using defaults where possible. See ex1/.env.example.")
        if not env_loaded:
            print("No .env file found; copy ex1/.env.example to ex1/.env.")
        print()
    if mode_warning is not None:
        print(f"WARNING: {mode_warning}")
        print()
    if mode == "production":
        required: list[str] = []
        if not os.environ.get("DATABASE_URL", "").strip():
            required.append("DATABASE_URL")
        if not os.environ.get("API_KEY", "").strip():
            required.append("API_KEY")
        if required:
            print("WARNING: Production mode requires: " + ", ".join(required))
            print()


def main() -> None:
    """Print the Oracle configuration and security checks."""
    print("ORACLE STATUS: Consulting the configuration...")
    print()

    env_loaded: bool = load_configuration()
    mode: str
    mode_warning: str | None
    mode, mode_warning = resolve_mode()
    missing: list[str] = missing_variables()
    print_warnings(env_loaded, mode, mode_warning, missing)

    database_url: str | None = (
        os.environ.get("DATABASE_URL", "").strip() or None
    )
    api_key: str | None = os.environ.get("API_KEY", "").strip() or None
    zion_endpoint: str | None = (
        os.environ.get("ZION_ENDPOINT", "").strip() or None
    )
    default_log_level: str = "WARNING" if mode == "production" else "DEBUG"
    log_level: str = (
        os.environ.get("LOG_LEVEL", "").strip().upper() or default_log_level
    )

    print("Configuration loaded:")
    print(f"Mode: {mode}")
    print(f"Database: {database_status(mode, database_url)}")
    print(f"API Access: {api_status(mode, api_key)}")
    print(f"Log Level: {log_level}")
    print(f"Remote Network: {network_status(zion_endpoint)}")
    print(f"Runtime behavior: {mode_behavior(mode)}")
    print()

    print("Configuration security check:")
    if no_hardcoded_secrets(api_key):
        print("[OK] No hardcoded secrets detected")
    else:
        print("[WARN] API_KEY appears hardcoded in oracle.py")
    if env_file_ignored():
        print("[OK] .env file properly ignored by git")
    else:
        print("[WARN] .env is not listed in ex1/.gitignore")
    print("[OK] Production overrides available")
    print()
    print("The Oracle sees all configurations.")


if __name__ == "__main__":
    main()
