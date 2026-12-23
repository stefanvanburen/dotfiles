function gt --wraps "go test" --description 'Run go test with optional tparse formatting'
    # https://github.com/mfridman/tparse
    if command -q tparse
        # tparse drops the JSON build output events, so have go print compiler
        # errors as text: https://go.dev/doc/go1.24#go-command
        GODEBUG=gotestjsonbuildtext=1 go test -json $argv | tparse
    else
        go test $argv
    end
end
