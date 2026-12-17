#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  printf '用法：%s [桌面音效链接]\n启动 PlinkFX 音效工作台客户端。\n' "$0"
  exit 0
fi

if (( $# > 1 )) || [[ $# -eq 1 && "$1" != plinkfx-workbench://editor/#sound=* ]]; then
  printf '请提供一个 plinkfx-workbench://editor/#sound= 开头的桌面音效链接。\n' >&2
  exit 2
fi

CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if ! command -v node >/dev/null || ! command -v pnpm >/dev/null; then
  printf '从源码构建或启动客户端需要 Node.js 22.12+ 和 pnpm。\n' >&2
  exit 1
fi

if [[ ! -f node_modules/electron/shared-runtime.cjs || ! -x node_modules/.bin/electron || ! -x node_modules/.bin/vite ]]; then
  pnpm install --frozen-lockfile --prod=false
fi

pnpm run gallery:build
exec ./node_modules/.bin/electron desktop "$@"
