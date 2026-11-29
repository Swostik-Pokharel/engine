function scratch --description 'Scratch tier: make projects/scratch/<name> and cd into it'
    if test (count $argv) -ne 1
        echo "usage: scratch <name>"
        return 1
    end
    set -l dir (_proj_root)/scratch/$argv[1]
    mkdir -p $dir; and cd $dir
    echo "scratch: $dir (no repo, no ceremony)"
end
