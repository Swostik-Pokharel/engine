function promote --description 'Move projects/scratch/<name> to projects/<name> and make it a full project'
    if test (count $argv) -ne 1
        echo "usage: promote <name>"
        return 1
    end
    set -l root (_proj_root)
    set -l src $root/scratch/$argv[1]
    set -l dst $root/$argv[1]
    if not test -d $src
        echo "promote: $src not found"
        return 1
    end
    if test -e $dst
        echo "promote: $dst already exists"
        return 1
    end
    mv $src $dst; and cd $dst; or return 1
    if not test -d .git
        git init -q
    end
    _proj_scaffold $argv[1]
    git add -A
    git commit -q -m "Promote $argv[1] from scratch"
    _proj_index_add $argv[1] active
    echo "promote: $dst is now a full project (local only)."
end
