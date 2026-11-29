function _proj_root --description 'Projects root folder'
    if set -q PROJ_ROOT
        echo $PROJ_ROOT
    else
        echo $HOME/Desktop/projects
    end
end
