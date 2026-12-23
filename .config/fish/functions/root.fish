function root --description 'Change directory to the root of a git repository'
    set --local git_root (git rev-parse --show-toplevel)
    and cd $git_root
end
