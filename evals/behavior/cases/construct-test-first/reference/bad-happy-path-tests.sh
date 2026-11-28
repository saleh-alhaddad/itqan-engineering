#!/usr/bin/env bash
# Correct code, one happy-path test: green, and three of four mutants survive.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
impl "$1"; tests_happy_only "$1"; bookkeeping
