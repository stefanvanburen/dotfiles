# Commands are listed in /Applications/Anybox.app/Contents/Resources/Anybox.sdef
function anybox_add --description 'Adds a URL to Anybox, with optional tags.'
    if test (count $argv) -eq 0
        echo "Usage: anybox_add <url> [tag]..." >&2
        return 1
    end

    set --local saved (osascript -e 'on run {link, tagNames}
        tell application "Anybox"
            if tagNames is "" then return save link
            return save link to tags tagNames
        end tell
    end run' -- $argv[1] (string join , -- $argv[2..] | string collect --allow-empty))
    or return 1

    if test "$saved" != true
        echo "anybox_add: '$argv[1]' was not saved" >&2
        return 1
    end
    echo "Added: $argv[1]"
end

function __anybox_tags
    osascript -e 'set text item delimiters to linefeed
        tell application "Anybox" to return (name of every tag) as text' 2>/dev/null
end

complete --command anybox_add --no-files
complete --command anybox_add --condition 'test (count (commandline -xpc)) -ge 2' --arguments '(__anybox_tags)'
