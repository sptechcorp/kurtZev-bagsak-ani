#!/bin/sh
# Container start: bring the schema up to date, run first-time setup in the
# background (it only does what is missing), then serve HTTP + WebSocket
# (chat) with daphne.
set -e
# run_locked: with several copies starting together, one migrates and the
# others wait for it (Postgres advisory lock).
python manage.py run_locked migrate --noinput
python manage.py run_locked createcachetable
(python manage.py run_locked bootstrap_site || echo "bootstrap_site failed") &
# Anita's knowledge base: index the help documents once a Gemini key is set.
# Unchanged files are skipped with no API call, so later starts cost nothing.
if [ -n "${AI_EMBEDDING_API_KEY:-}${GEMINI_API_KEY:-}" ]; then
  (python manage.py run_locked ingest_knowledge_base || echo "ingest_knowledge_base failed") &
fi
exec daphne -b 0.0.0.0 -p "${PORT:-8080}" --proxy-headers config.asgi:application
