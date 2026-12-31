#Auth client and role mapping for the clinic

import logging
import os
from pathlib import Path

from dotenv import load_dotenv
from supabase import create_client

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")
LOG_PATH = ROOT / "docs" / "application.log"
LOG_PATH.parent.mkdir(parents=True, exist_ok=True)

logger = logging.getLogger("clinic.auth")
logger.setLevel(logging.INFO)
logger.propagate = False
if not logger.handlers:
    handler = logging.FileHandler(LOG_PATH, encoding="utf-8")
    handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
    logger.addHandler(handler)

_client = None
_current_role = None
_current_user_id = None
_ROLES = {"receptionist", "doctor", "nurse", "pharmacist", "admin", "patient"}


def get_client():
    #Return the Supabase client used for Auth and RLS-protected API calls
    global _client
    if _client is None:
        url = os.getenv("SUPABASE_URL")
        key = os.getenv("SUPABASE_PUBLISHABLE_KEY")
        if not url or not key:
            raise RuntimeError(
                "Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY in .env."
            )
        _client = create_client(url, key)
    return _client


def login(email, password):
    #Sign in through Supabase Auth and read the mapped role from PostgreSQL
    global _current_role, _current_user_id
    _current_role = None
    _current_user_id = None
    client = get_client()
    try:
        response = client.auth.sign_in_with_password({"email": email, "password": password})
        if not response or not response.session or not response.user:
            raise PermissionError("Supabase Auth did not return a user session.")

        role_result = client.rpc("get_user_role", {}).execute()
        role = role_result.data
        if role not in _ROLES:
            client.auth.sign_out()
            raise PermissionError("This account has no active role mapping in Supabase.")

        _current_role = role
        _current_user_id = response.user.id
        logger.info("auth_login_succeeded role=%s", role)
        return role
    except Exception as error:
        _current_role = None
        _current_user_id = None
        try:
            client.auth.sign_out()
        except Exception:
            pass
        logger.warning("auth_login_failed error_type=%s", type(error).__name__)
        raise


def logout():
    global _current_role, _current_user_id
    if _client is not None:
        try:
            _client.auth.sign_out()
        except Exception as error:
            logger.warning("auth_logout_failed error_type=%s", type(error).__name__)
    _current_role = None
    _current_user_id = None
    logger.info("auth_logout")


def get_role():
    if _current_role is None:
        raise PermissionError("Please log in first.")
    return _current_role


def get_user_id():
    get_role()
    return _current_user_id


def require_role(allowed_roles):
    role = get_role()
    if role not in allowed_roles:
        raise PermissionError("This account does not have permission for that operation.")
