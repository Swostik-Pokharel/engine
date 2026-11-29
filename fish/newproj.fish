function newproj --description 'Full tier: new repo in projects/<name>, or anywhere under uni/ with --uni'
    argparse p/py u/uni g/gh -- $argv; or return 1
    if test (count $argv) -ne 1
        echo "usage: newproj [--py] [--gh] <name>"
        echo "       newproj --uni [--py] <path under ~/Desktop/uni>"
        echo "  --gh  also create a PRIVATE GitHub repo and push the first commit"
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
    git init -q -b main
    if set -q _flag_py
        uv init -q .
    end
    _proj_scaffold $name
    git add -A
    git commit -q -m "Start $name"

    # uni work stays out of INDEX.md, so /plan-day never turns it into briefs
    if not set -q _flag_uni
        _proj_index_add $name active
    end

    if set -q _flag_gh
        # The pre-push hook allows CREATING main on a brand-new remote, never updating it.
        gh repo create $name --private --source . --push; or return 1
        echo "newproj: $dir created and pushed to a private GitHub repo."
    else
        echo "newproj: $dir created, first commit done (local only). Add GitHub later: gh repo create $name --private --source . --push"
    end
    echo "next: claude -> Shift+Tab (plan mode) -> fill docs/vision.md"
end
