#!/usr/bin/env bash
#MISE description="Verify TypeScript and shell tasks without model credentials"
set -euo pipefail

exec mise run check:offline
