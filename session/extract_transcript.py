"""Render a Claude Code JSONL session into readable Markdown transcripts."""

import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "17d01ca0-3c54-45a7-8034-8f0f97ba0339.jsonl"
CONVERSATION = ROOT / "conversation.md"
PROMPTS = ROOT / "user-prompts.md"


def text_of(content):
    if isinstance(content, str):
        return [("text", content)]
    parts = []
    for block in content or []:
        if not isinstance(block, dict):
            continue
        kind = block.get("type")
        if kind == "text":
            parts.append(("text", block.get("text", "")))
        elif kind == "thinking":
            parts.append(("thinking", block.get("thinking", "")))
        elif kind == "tool_use":
            detail = block.get("input") or {}
            for key in ("command", "file_path", "pattern", "description", "prompt"):
                if key in detail:
                    parts.append(("tool", f"{block.get('name')}: {str(detail[key])[:300]}"))
                    break
            else:
                parts.append(("tool", str(block.get("name"))))
        elif kind == "tool_result":
            parts.append(("result", ""))
    return parts


def main():
    counts = Counter()
    entries = []
    prompts = []
    meta = {}
    with SOURCE.open(encoding="utf-8") as handle:
        for line in handle:
            try:
                record = json.loads(line)
            except json.JSONDecodeError:
                counts["malformed"] += 1
                continue
            kind = record.get("type")
            counts[kind] += 1
            if kind in ("ai-title", "last-prompt"):
                meta[kind] = record.get("aiTitle") or record.get("lastPrompt")
            if kind not in ("user", "assistant"):
                continue
            message = record.get("message") or {}
            parts = text_of(message.get("content"))
            if not any(kind_of == "text" for kind_of, _ in parts):
                continue
            role = message.get("role") or kind
            stamp = record.get("timestamp", "")
            body = []
            for kind_of, value in parts:
                if kind_of == "text":
                    body.append(value.strip())
                elif kind_of == "thinking":
                    body.append(f"<thinking>{value.strip()}</thinking>")
                elif kind_of == "tool":
                    body.append(f"`[tool: {value}]`")
            content = "\n\n".join(part for part in body if part)
            entries.append(f"## {role} — {stamp}\n\n{content}\n")
            if role == "user" and not any(
                tag in content for tag in ("<command-name>", "<local-command-caveat>", "<system-reminder>")
            ):
                prompts.append(f"### {stamp}\n\n{content}\n")

    header = "# Claude session 17d01ca0-3c54-45a7-8034-8f0f97ba0339\n\n"
    header += f"Title: {meta.get('ai-title', 'unknown')}\n\n"
    header += f"Last prompt: {meta.get('last-prompt', 'unknown')}\n\n"
    header += f"Records: {sum(counts.values())} ({counts['user']} user, {counts['assistant']} assistant)\n\n---\n\n"
    CONVERSATION.write_text(header + "\n".join(entries), encoding="utf-8")
    PROMPTS.write_text(header + "\n".join(prompts), encoding="utf-8")
    print(f"wrote {len(entries)} messages, {len(prompts)} user prompts")
    print("record types:", dict(counts.most_common(12)))


if __name__ == "__main__":
    main()
