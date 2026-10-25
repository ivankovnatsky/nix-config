"""Constants for youtube."""

import os

USER_AGENT = "youtube/1.0.0"

DEFAULT_SECRETS_PATH = "~/.config/sops-nix/secrets"
DEFAULT_CLIENT_SECRET_PATH = f"{DEFAULT_SECRETS_PATH}/youtube-client-secret"
DEFAULT_API_KEY_PATH = f"{DEFAULT_SECRETS_PATH}/youtube-api-key"


def default_token_dir() -> str:
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    return os.path.join(base, "youtube")


READ_TOKEN_NAME = "token.json"
WRITE_TOKEN_NAME = "token_write.json"

AUTH_URI = "https://accounts.google.com/o/oauth2/v2/auth"
TOKEN_URI = "https://oauth2.googleapis.com/token"
API_BASE = "https://www.googleapis.com/youtube/v3"

READ_SCOPE = "https://www.googleapis.com/auth/youtube.readonly"
WRITE_SCOPE = "https://www.googleapis.com/auth/youtube.force-ssl"

CONSENT_TIMEOUT = 300

DAILY_QUOTA = 10_000
DELETE_COST = 50

# mostPopular stops paging after 200 results.
CHART_LIMIT = 200
