#!/bin/bash
set -euo pipefail

# Claude Code 클라우드 세션에서만 실행한다
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# markitdown(저장소 안 tools/markitdown)을 시스템 Python에 editable로 설치한다.
# 설치에 영향을 주는 파일이 바뀌었을 때만 다시 설치한다.
pkg=tools/markitdown/packages/markitdown
pyhashes="$(python3 -I -c 'import sysconfig; print(sysconfig.get_path("purelib"))')/.session-start.sha256"
if ! sha256sum --check --status "$pyhashes" 2>/dev/null \
  || ! python3 -I -c 'import importlib.util, os, sys; s = importlib.util.find_spec("markitdown"); sys.exit(not (s and s.origin and os.path.realpath(s.origin).startswith(os.path.realpath(sys.argv[1]) + os.sep)))' "$pkg/src" 2>/dev/null \
  || ! command -v markitdown >/dev/null; then
  rm -f "$pyhashes"
  python3 -m pip install --quiet --root-user-action=ignore -e "$pkg[all]"
  sha256sum .claude/hooks/session-start.sh "$pkg/pyproject.toml" > "$pyhashes" || rm -f "$pyhashes"
fi
