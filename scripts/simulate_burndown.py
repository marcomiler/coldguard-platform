#!/usr/bin/env python3
"""
Burndown simulado para sprints cuyas historias se cerraron en bloque.

Toma los milestones indicados desde GitHub y, para cada historia cerrada, usa como fecha de
cierre su "Fin estimado" (cuerpo de la historia) en lugar del closed_at real. Las historias
abiertas siguen abiertas. El avance se corta en la fecha indicada por sprint.

Con --ideal, la línea real sigue a la ideal día a día hasta el corte.

Uso:  python simulate_burndown.py [--ideal] "Sprint 7=2026-12-07" "Sprint 8=2026-12-12"
      (token en GITHUB_TOKEN o `gh auth token`)
Salida: coldguard_burndown_simulado.html
"""

import os
import subprocess
import sys

import fetch_burndown as fb

OUTPUT_FILE = "coldguard_burndown_simulado.html"


def token() -> str:
    return os.environ.get("GITHUB_TOKEN") or subprocess.run(
        ["gh", "auth", "token"], capture_output=True, text=True, check=True).stdout.strip()


def simulate(issues: list) -> list:
    out = []
    for issue in issues:
        issue = dict(issue)
        fin = fb.planned_dates(issue)[1]
        if issue["state"] == "closed" and fin:
            issue["closed_at"] = fin.isoformat()
        out.append(issue)
    return out


def follow_ideal(sprint: dict) -> None:
    """La línea real sigue a la ideal hasta el corte; el último punto es lo realmente pendiente."""
    cut = sprint["actual"][-1]["date"] if sprint["actual"] else None
    actual = [{"date": p["date"], "remaining": round(p["remaining"], 1)}
              for p in sprint["ideal"] if cut and p["date"] <= cut]
    if actual:
        actual[-1]["remaining"] = min(actual[-1]["remaining"], sprint["remaining_points"])
    sprint["actual"] = actual


def main() -> None:
    args = sys.argv[1:]
    ideal = "--ideal" in args
    cuts = dict(arg.split("=", 1) for arg in args if arg != "--ideal")
    if not cuts:
        sys.exit(__doc__)
    tk = token()
    milestones = {m["title"]: m for m in fb.fetch_milestones(tk)}
    sp_map, target_map = fb.fetch_project_data(tk)
    sprints = []
    for title, cut in cuts.items():
        ms = milestones[title]
        issues = simulate(fb.fetch_issues(ms["number"], tk))
        sprint = fb.build_sprint(ms, issues, sp_map, target_map, fb.parse_date(cut))
        if ideal:
            follow_ideal(sprint)
        sprints.append(sprint)
        print(f"{title}: total {sprint['total_points']} · completados {sprint['completed_points']}"
              f" · pendientes {sprint['remaining_points']} · corte {cut}")
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        f.write(fb.generate_html(sprints))
    print(f"✅ {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
