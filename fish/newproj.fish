function newproj --description 'Full tier: new repo in projects/<name>, or anywhere under uni/ with --uni'
    argparse p/py u/uni -- $argv; or return 1
    if test (count $argv) -ne 1
        echo "usage: newproj [--py] <name>"
        echo "       newproj --uni [--py] <path under ~/Desktop/uni>"
        return 1
    end
    if set -q _flag_uni
        if set -q UNI_ROOT
            set dir $UNI_ROOT/$argv[1]
        else
            set dir $HOME/Desktop/uni/$argv[1]
        end
    else
        set dir (_proj_root)/$argv[1]
    end
    set -l name (basename $dir)
    if test -e $dir
        echo "newproj: $dir already exists"
        return 1
    end
    mkdir -p $dir; and cd $dir; or return 1
    git init -q
    if set -q _flag_py
        uv init -q .
    end
    _proj_scaffold $name
    git add -A
    git commit -q -m "Start $name"
    echo "newproj: $dir created, first commit done (local only)."
    echo "next: claude -> Shift+Tab (plan mode) -> fill docs/vision.md"
end
