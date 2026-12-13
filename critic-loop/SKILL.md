---
name: critic-loop
description: Iterate on Roblox models or UI with a separate critic agent until the score reaches a threshold (default 9.2/10). Use when the user asks for critic passes, "keep iterating until it's good", a score out of 10, or a polish loop on models, maps, menus or HUD.
---

# Critic loop

Target: **9.2/10** unless the user gives another number.

1. Screenshot the current state in Studio: in-game and edit view, every screen or model being judged.
2. Spawn a fresh Sonnet subagent as critic (running this skill is the request for it). Give it only the screenshots and reference images, never your own opinion or the last score. It plays a 10-year-old simulator fan and returns: score /10, top 5 problems, what gets it to the target.
3. Fix the top 5, biggest visual win first.
4. Screenshot again and repeat.

Stop when the score reaches the target. Also stop and report if two rounds in a row gain nothing, or after 6 rounds: show the scores per round and what is still wrong. Never round a score up.
