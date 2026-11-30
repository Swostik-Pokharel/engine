function _proj_index_add --description 'Add "| name | status | line |" to projects/INDEX.md if missing'
    # usage: _proj_index_add <name> [status] ; status defaults to active
    set -l name $argv[1]
    set -l proj_status active
    test (count $argv) -ge 2; and set proj_status $argv[2]
    set -l index (_proj_root)/INDEX.md
    if not test -e $index
        echo "_proj_index_add: $index not found, skipped"
        return 0
    end
    if grep -q "^| *$name *|" $index
        return 0   # already listed
    end
    # insert after the last table row so the "Not projects:" notes stay below the table
    set -l row (printf '| %-17s | %-6s | %-57s |' $name $proj_status 'TODO: one line')
    awk -v row="$row" '
        { lines[NR] = $0; if ($0 ~ /^\|/) last = NR }
        END { for (i = 1; i <= NR; i++) { print lines[i]; if (i == last) print row } }
    ' $index >$index.tmp; and mv $index.tmp $index
    echo "INDEX.md: added $name ($proj_status)"
end
