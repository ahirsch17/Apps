#!/bin/sh
# Compiles the real grading code with a tiny harness and checks that every coach line is accepted
# by its own beat, parroting the question fails, and every phrase satisfies its own mustHear tokens.
# Usage: docs/tools/gradecheck.sh [language code]   (from the repo root)
set -e
cd "$(dirname "$0")/../../Parla"
OUT=$(mktemp -d)
cp ../docs/tools/gradecheck_main.swift "$OUT/main.swift"
swiftc -o "$OUT/check" "$OUT/main.swift" ../docs/tools/gradecheck_stubs.swift \
  Models/Language.swift Learn/CurriculumSchema.swift Learn/SpeechGrade.swift Learn/SpeakPath.swift Learn/FamilyTopics.swift Learn/FamilyWords.swift \
  Learn/SpanishPath.swift Learn/SpanishAP.swift Learn/SpanishSurvival.swift Learn/DeepTopics.swift \
  Learn/GermanPath.swift Learn/ItalianPath.swift Learn/TagalogPath.swift Learn/KoreanPath.swift \
  Learn/HindiPath.swift Learn/MandarinPath.swift Learn/RussianPath.swift Learn/PortuguesePath.swift Learn/PortugueseSurvival.swift Learn/HindiAdvanced.swift Learn/KoreanAdvanced.swift Learn/PortugueseAdvanced.swift Learn/TagalogAdvanced.swift Learn/GermanAdvanced.swift Learn/RussianAdvanced.swift Learn/ItalianAdvanced.swift Learn/MandarinAdvanced.swift
"$OUT/check" "$@"
