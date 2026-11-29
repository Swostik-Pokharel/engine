function _proj_scaffold --description 'Create pipeline files if missing (never overwrites)'
    set -l name $argv[1]
    set -l today (date +%Y-%m-%d)
    mkdir -p docs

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
            '' \
            '## Conventions' \
            'TODO: only things Claude would get wrong without being told.' \
            '' \
            '## Docs' \
            '- docs/vision.md: why and what' \
            '- docs/requirements.md: what done looks like' \
            '- docs/log.md: session log (append an entry after each task)' >CLAUDE.md
    end

    if not test -e docs/vision.md
        printf '%s\n' "# $name: vision" '' '## Problem' '' '## Who it is for' '' '## What done looks like' '' '## Out of scope' >docs/vision.md
    end

    if not test -e docs/log.md
        printf '%s\n' \
            "# $name: log" \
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

    if not test -e .gitignore
        printf '%s\n' '.env' '.env.*' '!.env.example' '.DS_Store' 'CLAUDE.local.md' '.claude/settings.local.json' >.gitignore
    end
end
