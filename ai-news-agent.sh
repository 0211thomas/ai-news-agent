#!/bin/bash
# =============================================================
# KI-Nachrichten-Agent mit Claude Code
# Wird täglich per Cron ausgeführt und erstellt einen
# kuratierten AI-News-Digest.
# =============================================================

set -euo pipefail

# Konfiguration
PROJECT_PATH="/mnt/c/Users/tj/Documents/claudecode/ai-news-agent"
OUTPUT_DIR="$PROJECT_PATH/reports"
DATE=$(date +%Y-%m-%d)
REPORT_FILE="$OUTPUT_DIR/ai-news-$DATE.md"

mkdir -p "$OUTPUT_DIR"

cd "$PROJECT_PATH"

# Claude Code im Headless-Modus (-p) mit Web-Suche ausführen
claude -p --allowedTools "WebSearch,View,Write" << 'PROMPT' > "$REPORT_FILE" 2>&1

Du bist ein KI-Nachrichten-Kurator. Deine Aufgabe:

1. Suche nach den wichtigsten KI-Neuigkeiten der letzten 24 Stunden.
   Berücksichtige NUR Nachrichten von heute oder gestern – ignoriere alles Ältere.
   Nutze mehrere Suchanfragen:
   - "AI news today"
   - "AI news last 24 hours"
   - "LLM news today"
   - "AI regulation news today"
   - "AI startup funding news today"

2. Wähle die 5-7 relevantesten Nachrichten der letzten 24 Stunden aus.
   Ignoriere Artikel, die älter als 24 Stunden sind.

3. Erstelle einen kuratierten Digest im Markdown-Format:
   - Überschrift mit Datum
   - Für jede Nachricht: Titel, 2-3 Sätze Zusammenfassung, Quelle/Link
   - Am Ende: Ein kurzes "Einschätzung"-Fazit zu den wichtigsten Trends

4. Schreibe den Bericht auf Deutsch.

Formatiere den Output als sauberes Markdown.
PROMPT

echo "✅ AI-News-Digest erstellt: $REPORT_FILE"

# Per E-Mail versenden
mail -s "🤖 KI-News Digest $DATE" tj@jitc.de < "$REPORT_FILE"

# Optional: An Slack senden
# curl -X POST -H 'Content-type: application/json' \
#   --data "{\"text\": \"$(cat $REPORT_FILE)\"}" \
#   "$SLACK_WEBHOOK_URL"
