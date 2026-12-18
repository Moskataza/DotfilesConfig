---
name: gdrive-skill-pack
description: "Package and validate a reusable cross-account Skill bundle under 04_skills/<skill-name>/ (enforcing <=10 files, <=100MB each, and generating SKILL.bundle.txt for web Gemini attachment)."
---

# GDrive Skill Pack

Package reusable cross-account Skills under `04_skills/<skill-name>/` so any Google account or local agent can load the same instructions and reference files without exceeding Gemini web's 10-file prompt attachment limit.

## Steps

1. Verify mount: `gdrive-lib mount --status`.
2. Ensure `04_skills/<skill-name>/SKILL.md` exists with clear instructions, constraints, and expected outputs.
3. Keep supporting references inside `04_skills/<skill-name>/` concise and consolidated so the total file count (including the generated `SKILL.bundle.txt`) stays `<= 10` files and each file is `<= 100 MB`.
4. Run `gdrive-lib pack --skill <skill-name>` to generate `SKILL.bundle.txt` and validate file count and size caps.
5. Run `gdrive-lib index --write` and `gdrive-lib doctor` to confirm zero duplicates and clean compliance.
