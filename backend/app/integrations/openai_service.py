from __future__ import annotations

"""Thin OpenAI wrapper used by the BeeACT field assistant."""

import json
from typing import Any

from app.config import get_settings


class OpenAIService:
    """Generate assistant replies using OpenAI when configured."""

    def __init__(self) -> None:
        self._settings = get_settings()

    @property
    def is_configured(self) -> bool:
        return bool(self._settings.openai_api_key)

    def generate_field_assistant_reply(
        self,
        *,
        context: dict[str, Any],
        question: str,
        locale: str,
    ) -> dict[str, Any] | None:
        """Return a structured assistant reply or None if OpenAI is unavailable."""
        if not self.is_configured:
            return None

        try:
            from openai import OpenAI
        except ImportError:
            return None

        client = OpenAI(api_key=self._settings.openai_api_key)
        response = client.responses.create(
            model=self._settings.openai_model,
            input=[
                {
                    "role": "system",
                    "content": (
                        "You are BeeACT Field Assistant, an operational beekeeping copilot. "
                        "Respond with a compact JSON object with keys: summary, risk_level, next_action, rationale. "
                        "Use risk_level values only: low, medium, high. "
                        f"Write the response in the requested locale: {locale}. "
                        "Ground every answer in the provided hive data, avoid legal or medical certainty, "
                        "and keep recommendations practical for the next field action."
                    ),
                },
                {
                    "role": "user",
                    "content": (
                        f"Question: {question}\n"
                        f"Hive context JSON: {json.dumps(context, ensure_ascii=True)}"
                    ),
                },
            ],
        )
        output_text = getattr(response, "output_text", "").strip()
        if not output_text:
            return None

        try:
            payload = json.loads(output_text)
        except json.JSONDecodeError:
            return {
                "summary": output_text,
                "risk_level": "medium",
                "next_action": "Review the hive in the field and confirm the recommendation.",
                "rationale": "OpenAI returned an unstructured answer, so BeeACT preserved the response as-is.",
            }

        if not isinstance(payload, dict):
            return None
        return payload

    def generate_operations_copilot_reply(
        self,
        *,
        context: dict[str, Any],
        locale: str,
    ) -> dict[str, Any] | None:
        """Return a structured operations copilot reply or None if OpenAI is unavailable."""
        if not self.is_configured:
            return None

        try:
            from openai import OpenAI
        except ImportError:
            return None

        client = OpenAI(api_key=self._settings.openai_api_key)
        response = client.responses.create(
            model=self._settings.openai_model,
            input=[
                {
                    "role": "system",
                    "content": (
                        "You are BeeACT Operational Copilot. "
                        "Respond with a compact JSON object with keys: overview, focus_area, priorities, rationale. "
                        "priorities must be an array of 1 to 3 short strings. "
                        f"Write the response in the requested locale: {locale}. "
                        "Ground every recommendation in the provided apiary context and prioritize concrete field work for today."
                    ),
                },
                {
                    "role": "user",
                    "content": (
                        "Generate today's operational summary for the beekeeper.\n"
                        f"Operations context JSON: {json.dumps(context, ensure_ascii=True)}"
                    ),
                },
            ],
        )
        output_text = getattr(response, "output_text", "").strip()
        if not output_text:
            return None

        try:
            payload = json.loads(output_text)
        except json.JSONDecodeError:
            return {
                "overview": output_text,
                "focus_area": "",
                "priorities": [],
                "rationale": "OpenAI returned an unstructured reply, so BeeACT preserved the response as-is.",
            }

        if not isinstance(payload, dict):
            return None
        return payload

    def generate_inspection_draft(
        self,
        *,
        context: dict[str, Any],
        notes: str,
        locale: str,
    ) -> dict[str, Any] | None:
        """Return a structured inspection draft from free-form notes."""
        if not self.is_configured:
            return None

        try:
            from openai import OpenAI
        except ImportError:
            return None

        client = OpenAI(api_key=self._settings.openai_api_key)
        response = client.responses.create(
            model=self._settings.openai_model,
            input=[
                {
                    "role": "system",
                    "content": (
                        "You are BeeACT Natural Logging. "
                        "Transform the beekeeper's free-form notes into a compact JSON object with keys: "
                        "queen_seen, brood_frames, honey_frames, pollen_frames, temperament, notes, summary. "
                        "Use integer values 0 to 20 for frame counts. "
                        f"Write summary and notes in the requested locale: {locale}. "
                        "Do not invent precise values unless the text strongly implies them; otherwise use conservative defaults."
                    ),
                },
                {
                    "role": "user",
                    "content": (
                        f"Field notes: {notes}\n"
                        f"Hive context JSON: {json.dumps(context, ensure_ascii=True)}"
                    ),
                },
            ],
        )
        output_text = getattr(response, "output_text", "").strip()
        if not output_text:
            return None

        try:
            payload = json.loads(output_text)
        except json.JSONDecodeError:
            return None

        if not isinstance(payload, dict):
            return None
        return payload
