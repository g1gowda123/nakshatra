#!/usr/bin/env bash
# Nakshatra launcher — run the game, open the editor, test, or build the web version.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="$ROOT/nakshatra"
GODOT="${GODOT:-godot}"
PORT="${PORT:-8000}"

usage() {
  cat <<EOF
Nakshatra launcher

  ./start.sh              Run the game
  ./start.sh editor       Open the project in the Godot editor
  ./start.sh test         Run the test suite
  ./start.sh web          Build the web version and serve it on :$PORT
  ./start.sh build        Build the web version only
  ./start.sh help         Show this message

Environment:
  GODOT=/path/to/godot    Use a specific Godot binary (default: godot)
  PORT=9000 ./start.sh web  Serve on another port
EOF
}

need_godot() {
  if ! command -v "$GODOT" >/dev/null 2>&1; then
    echo "Godot not found: $GODOT" >&2
    echo "Set GODOT=/path/to/godot or install Godot 4.x." >&2
    exit 1
  fi
}

case "${1:-run}" in
  run|game|"")
    need_godot
    echo "Starting Nakshatra…"
    exec "$GODOT" --path "$PROJECT"
    ;;
  editor|edit)
    need_godot
    echo "Opening the Godot editor…"
    exec "$GODOT" -e --path "$PROJECT"
    ;;
  test|tests)
    need_godot
    exec bash "$ROOT/tools/run_tests.sh"
    ;;
  build)
    need_godot
    exec bash "$ROOT/tools/build_web.sh"
    ;;
  web|serve)
    need_godot
    bash "$ROOT/tools/build_web.sh"
    echo
    echo "Serving $PROJECT/build/web on http://localhost:$PORT"
    echo "Press Ctrl+C to stop."
    cd "$PROJECT/build/web"
    exec python3 -m http.server "$PORT"
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    echo "Unknown command: $1" >&2
    echo >&2
    usage >&2
    exit 2
    ;;
esac
