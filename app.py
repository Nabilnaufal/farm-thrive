"""Vercel entrypoint for the SoilSense FastAPI backend."""

from backend.app.main import app

__all__ = ['app']
