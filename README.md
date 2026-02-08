# 🤖 KI-Nachrichten-Agent mit Claude Code – Setup-Anleitung

## Übersicht

Dieser Agent nutzt Claude Code im Headless-Modus (`claude -p`), um jeden Morgen automatisch die wichtigsten KI-Nachrichten zu recherchieren, zusammenzufassen und dir als Markdown-Digest bereitzustellen.

---

## Voraussetzungen

- **Claude Code** installiert (`npm install -g @anthropic-ai/claude-code`)
- **Node.js** (v18+)
- Ein gültiger **Anthropic API Key** (in `ANTHROPIC_API_KEY` Umgebungsvariable)
- Linux/macOS mit Cron

## Schnellstart

### 1. Projekt einrichten

```bash
mkdir -p ~/ai-news-agent/reports
cp ai-news-agent.sh ~/ai-news-agent/
chmod +x ~/ai-news-agent/ai-news-agent.sh
```

### 2. Cron-Job einrichten

Öffne dein Crontab:

```bash
crontab -e
```

Füge diese Zeile hinzu (täglich um 7:00 Uhr):

```cron
0 7 * * * /bin/bash -l -c '$HOME/ai-news-agent/ai-news-agent.sh' >> $HOME/ai-news-agent/cron.log 2>&1
```

> **Wichtig:** Das `-l` Flag sorgt dafür, dass dein voller PATH geladen wird (inkl. Node.js und Claude Code).

### 3. Testen

```bash
# Manuell ausführen zum Testen:
bash ~/ai-news-agent/ai-news-agent.sh

# Ergebnis prüfen:
cat ~/ai-news-agent/reports/ai-news-$(date +%Y-%m-%d).md
```

---

## Erweiterungsmöglichkeiten

### A) Zustellung per E-Mail

Kommentiere die `mail`-Zeile im Script ein und konfiguriere `sendmail` oder `msmtp`.

### B) Zustellung per Slack

```bash
export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/DEIN/WEBHOOK/URL"
```

Kommentiere die `curl`-Zeile im Script ein.

### C) Custom Claude Code Agent (fortgeschritten)

Du kannst einen dedizierten Subagenten erstellen, der auf Nachrichtenrecherche spezialisiert ist:

```bash
# In Claude Code:
/agents
# → "Create new agent" → "User-level"
```

Erstelle die Datei `~/.claude/agents/ai-news-curator.md`:

```markdown
---
name: ai-news-curator
description: Recherchiert und kuratiert die wichtigsten KI-Nachrichten des Tages.
tools:
  - WebSearch
  - Write
  - View
model: sonnet
---

Du bist ein erfahrener Tech-Journalist, spezialisiert auf Künstliche Intelligenz.

## Deine Aufgabe
Recherchiere die wichtigsten KI-Neuigkeiten und erstelle einen
professionellen deutschsprachigen Digest.

## Recherche-Strategie
- Suche nach mindestens 5 verschiedenen Themengebieten
- Priorisiere: Durchbrüche, Regulierung, große Launches, Funding-Runden
- Ignoriere: Clickbait, unbelegte Gerüchte, reine Meinungsartikel

## Output-Format
Sauberes Markdown mit Datum, Zusammenfassungen und Quellen.
```

### D) GitHub Actions (für serverlose Ausführung)

```yaml
# .github/workflows/ai-news.yml
name: Daily AI News Digest

on:
  schedule:
    - cron: '0 6 * * *'  # Täglich um 6 UTC
  workflow_dispatch:       # Manueller Trigger

jobs:
  news-digest:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install Claude Code
        run: npm install -g @anthropic-ai/claude-code

      - name: Generate AI News Digest
        env:
          ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
        run: bash ai-news-agent.sh

      - name: Upload Report
        uses: actions/upload-artifact@v4
        with:
          name: ai-news-${{ github.run_id }}
          path: reports/
```

### E) Claude Code Scheduler Plugin

Noch einfacher – mit dem Scheduler-Plugin direkt in Claude Code:

```bash
# Plugin installieren
/plugin marketplace add jshchnz/claude-code-scheduler
/plugin install scheduler@claude-code-scheduler

# Dann einfach sagen:
# "Jeden Morgen um 7 Uhr: Recherchiere die Top-KI-News
#  und speichere einen Digest in ~/ai-news-agent/reports/"
```

---

## Tipps

- **Kosten im Blick behalten:** Jeder Lauf verbraucht API-Tokens. Mit Sonnet bleibst du kostengünstig.
- **Prompt verfeinern:** Passe die Suchanfragen und das Ausgabeformat an deine Interessen an (z.B. nur Open-Source-KI, nur Regulierung, etc.).
- **Memory nutzen:** Wenn du den Agenten als Subagent definierst, kann er sich Muster merken und den Digest über Zeit verbessern.
- **Worktree-Isolation:** Für Sicherheit kannst du den Agenten in einem isolierten Git-Worktree laufen lassen.

---

## Architektur-Überblick

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐
│  Cron / GH   │────▶│ Claude Code   │────▶│  Web Search     │
│  Actions      │     │ (Headless)    │     │  (Recherche)    │
└─────────────┘     └──────┬───────┘     └─────────────────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Markdown     │
                    │ Digest       │
                    └──────┬───────┘
                           │
              ┌────────────┼────────────┐
              ▼            ▼            ▼
        ┌──────────┐ ┌──────────┐ ┌──────────┐
        │  Datei   │ │  E-Mail  │ │  Slack   │
        └──────────┘ └──────────┘ └──────────┘
```
