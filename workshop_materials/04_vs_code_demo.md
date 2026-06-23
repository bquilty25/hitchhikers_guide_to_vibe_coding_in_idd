# VS Code + Copilot Agent Workflow Guide

## Overview

This guide covers the agent-era Copilot workflow in VS Code (April 2026). GitHub Copilot now supports:

- **Workspace instructions** (`.github/copilot-instructions.md`) — project-wide rules read every session
- **File instructions** (`*.instructions.md`) — auto-loaded when editing matching file types
- **Custom agents** (`*.agent.md`) — specialist sub-agents with specific tools and personas
- **Reusable prompts** (`*.prompt.md`) — task templates invoked with `/`
- **Hooks** (`*.json`) — deterministic shell commands at agent lifecycle events

---

## 1. Selecting an Agent

Open Copilot Chat (`Ctrl/Cmd + Shift + I`) and click the agent dropdown (top of the chat panel):

- **agent** (default) — general-purpose
- **Analyst** — epidemiological data analysis, uses read/edit/search/execute
- **Tester** — unit test generation with testthat, mirrors source structure
- **Documenter** — README, vignettes, docs; no execute access

Agents appear in the picker automatically once `.github/agents/*.agent.md` files exist in the workspace.

**Troubleshooting — agent not appearing:**

- File must be in `.github/agents/` (not root `.github/`)
- File extension must be `.agent.md` (not plain `.md`)
- YAML frontmatter must be valid — no unescaped colons, no tabs (use spaces)
- Open the file and check the frontmatter visually

---

## 2. How Instructions Load

Instructions auto-load when you edit files matching their `applyTo` glob — no action needed.

**To verify:** open an `.R` file and ask Copilot *"What coding style are you following?"* — it should
describe the tidyverse conventions from `r-style.instructions.md`.

**Troubleshooting — instructions not loading:**

- Check the `applyTo` glob matches your file path (e.g., `"**/*.R"` matches `R/analysis.R`)
- Instructions with only a `description` (no `applyTo`) are on-demand — the agent discovers them
  from the description text; make sure the description includes relevant keyword phrases
- Use a YAML linter if you suspect frontmatter syntax errors

---

## 3. Running Prompts

Invoke prompts from the Copilot Chat input with `/`:

```
/new-analysis Analyse dengue case counts by week and province
/create-vignette temporal trends analysis in R/trends.R
```

The text after the prompt name is passed as `$ARGUMENTS` to the prompt body.

Prompts live in `.github/prompts/*.prompt.md`.

---

## 4. Working with an Analysis Spec

For multi-part analyses, write a specification first (see `06_analysis_plan.md`),
then hand it to the Analyst agent:

```
@Analyst Read workshop_materials/06_analysis_plan.md and implement everything it describes.
```

The spec should define:

- What functions to create and in which file
- Acceptance criteria for each function (which become tests)
- What the output Quarto report should contain

---

## 5. Hooks

Hooks are in `.github/hooks/`. The `post-edit.json` hook runs `styler::style_dir("R/")` after every
file edit, keeping code formatted automatically.

**To verify hooks are working:** edit a `.R` file with broken formatting (misaligned indentation).
After Copilot writes the file, it should auto-format.

---

## 6. Example Prompts for This Project

### Analyst agent

```
Perform the temporal trends analysis on the malaria dataset. Follow the project conventions.
```

```
Summarise the age distribution of malaria cases by district and create the appropriate plot.
```

```
@Analyst Read workshop_materials/06_analysis_plan.md and implement all functions and the vignette.
```

### Tester agent

```
Write unit tests for all functions in R/analysis.R.
```

```
Add edge case tests for empty districts and missing data to tests/testthat/test-analysis.R.
```

### Documenter agent

```
Update README.md to reflect the current repo structure.
```

```
Create a vignette at vignettes/malaria-surveillance.qmd using the functions in R/analysis.R.
```

---

## 7. Troubleshooting Reference

| Symptom | Likely cause | Fix |
|---------|-------------|-----|
| Agent not in picker | YAML frontmatter error | Check for tabs, unescaped colons in frontmatter |
| Instructions not loading | Wrong `applyTo` glob | Check glob matches actual file paths |
| Hook not running | JSON syntax error | Validate `.github/hooks/*.json` |
| Agent ignores instructions | Instructions file too large | Split into multiple focused files |
| Prompt not appearing | Missing `description` | Add `description:` to frontmatter |
| Style not applied | Hook not installed | Check `.github/hooks/` exists; verify styler is installed |
