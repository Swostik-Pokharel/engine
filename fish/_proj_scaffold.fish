function _proj_scaffold --description 'Create pipeline files if missing (never overwrites)'
    set -l name $argv[1]
    set -l today (date +%Y-%m-%d)
    mkdir -p docs/briefs .claude

    if not test -e README.md
        printf '# %s\n\nOne line: what this is.\n\n## Run\n\nTODO\n' $name >README.md
    end

    if not test -e CLAUDE.md
        printf '%s\n' \
            "# $name" \
            '' \
            '## What it is' \
            'TODO: one or two lines. Full vision in docs/vision.md.' \
            '' \
            '## Stack' \
            TODO \
            '' \
            '## Run / test' \
            'TODO: exact commands.' \
            'Test: TODO (ONE command that exits non-zero on failure, so unattended work can check itself).' \
            '' \
            '## Conventions' \
            'TODO: only things Claude would get wrong without being told.' \
            '' \
            '## Docs' \
            '- docs/vision.md: why and what' \
            '- docs/requirements.md: what done looks like' \
            '- docs/log.md: session log (append an entry after each task)' \
            '- docs/briefs/: one brief per feature, written by /plan-day' >CLAUDE.md
    end

    if not test -e docs/vision.md
        printf '%s\n' "# $name: vision" '' '## Problem' '' '## Who it is for' '' '## What done looks like' '' '## Out of scope' >docs/vision.md
    end

    if not test -e docs/requirements.md
        printf '%s\n' \
            "# $name: requirements" \
            '' \
            'What "done" means, checkable. /plan-day turns these into briefs.' \
            '' \
            '## Must' \
            '- [ ] ' \
            '' \
            '## Should' \
            '- [ ] ' \
            '' \
            '## Won'"'"'t (for now)' \
            '- ' >docs/requirements.md
    end

    if not test -e docs/log.md
        # The Status block only seeds the vault note brain/Projects/<name>.md
        # the first time /eod sees this project; after that the vault is the source.
        printf '%s\n' \
            "# $name: log" \
            '' \
            '## Status' \
            '- Phase: started' \
            "- Last done: scaffold ($today)" \
            '- Next: plan-mode vision interview (fill docs/vision.md)' \
            '- Blocked / don'"'"'t understand: —' \
            '' \
            '---' \
            '<!-- dated entries go below: ## YYYY-MM-DD: <task> -->' \
            '' \
            'One entry per task. Claude fills Built/Decisions/Concepts; I fill "Didn'"'"'t understand".' \
            'This is the input for the /eod Q&A.' \
            '' \
            "## $today: project started" \
            '- Built: scaffold' \
            '- Decisions:' \
            '- Concepts:' \
            "- Didn't understand:" \
            '- Next: plan-mode vision interview' >docs/log.md
    end

    if not test -e docs/briefs/.gitkeep
        touch docs/briefs/.gitkeep   # git doesn't track empty folders; this keeps briefs/ in the repo
    end

    if not test -e .env.example
        printf '%s\n' '# Copy to .env and fill in. .env is gitignored; this file lists the names only.' >.env.example
    end

    if not test -e .claude/settings.json
        # Per-project Claude permissions. Projects are "open"; this only walls off secrets.
        printf '%s\n' \
            '{' \
            '  "permissions": {' \
            '    "deny": ["Read(./.env)", "Read(./.env.*)", "Edit(./.env)", "Edit(./.env.*)"]' \
            '  }' \
            '}' >.claude/settings.json
    end

    if not test -e .gitignore
        printf '%s\n' '.env' '.env.*' '!.env.example' '.DS_Store' 'CLAUDE.local.md' '.claude/settings.local.json' >.gitignore
    end
end
