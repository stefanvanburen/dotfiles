# https://goodlinks.app/api/#add-a-link
#
# GoodLinks fetches the title, summary, and author itself, so --title and
# --summary are only for overriding them. Adding a URL that's already saved
# updates it: given tags replace its tags, and omitted fields are unchanged.
#
# The API token (GoodLinks settings → API) is stored in the macOS login
# keychain. To set it up once:
#   security add-generic-password -a "$USER" -s goodlinks-api -w 'YOUR_TOKEN'
function goodlinks_add --description 'Adds a URL to GoodLinks, with optional tags and metadata.'
    argparse 't/title=' 's/summary=' starred -- $argv
    or return 1

    if test (count $argv) -eq 0
        echo "Usage: goodlinks_add [--title <title>] [--summary <summary>] [--starred] <url> [tag]..." >&2
        return 1
    end

    set --local token (security find-generic-password -s goodlinks-api -w)
    or return 1

    set --local body (jq --null-input --compact-output \
        --arg title "$_flag_title" --arg summary "$_flag_summary" \
        --arg starred "$_flag_starred" \
        '$ARGS.positional as $args
        | {url: $args[0], tags: $args[1:], $title, $summary, starred: ($starred != "")}
        | with_entries(select(.value | IN("", [], false) | not))' --args -- $argv)
    or return 1

    set --local response (curl --silent --show-error --write-out '\n%{http_code}' \
        --oauth2-bearer $token --json $body http://localhost:9428/api/v1/links)
    or return 1

    if not string match --quiet '2*' -- $response[-1]
        echo "goodlinks_add: '$argv[1]' failed (HTTP $response[-1]): $response[1..-2]" >&2
        return 1
    end
    echo "Added: $argv[1]"
end
