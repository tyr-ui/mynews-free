#!/usr/bin/env bash
set -euo pipefail
python -m unittest discover -s tests -v
npm test
python scripts/build_reader_helper.py
git diff --exit-code -- site/mynews-reader.user.js
