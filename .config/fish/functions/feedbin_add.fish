# https://github.com/feedbin/feedbin-api/blob/master/content/subscriptions.md#create-subscription
#
# Password is stored in the macOS login keychain. To set it up once:
#   security add-generic-password -a stefan@vanburen.xyz -s feedbin-api -w 'YOUR_PASSWORD'
function feedbin_add --description 'Adds a feed or website URL to Feedbin, with optional tags.'
    if test (count $argv) -eq 0
        echo "Usage: feedbin_add <url> [tag]..." >&2
        return 1
    end

    set --local url $argv[1]
    set --local tags $argv[2..]
    set --local user stefan@vanburen.xyz
    set --local pass (security find-generic-password -s feedbin-api -w)
    or return 1
    set --local response (curl --silent --show-error --write-out '\n%{http_code}' \
        --user "$user:$pass" --json (jo feed_url=$url) \
        https://api.feedbin.com/v2/subscriptions.json)
    set --local body $response[1..-2]
    switch "$response[-1]"
        case 201
            echo $body | jq --raw-output '"Added: \(.title)\t\(.feed_url)"'
        case 302
            echo $body | jq --raw-output '"Already subscribed: \(.title)\t\(.feed_url)"'
        case 300
            echo "feedbin_add: '$url' has multiple feeds; pick one:" >&2
            echo $body | jq --raw-output '.[] | "  \(.feed_url)\t\(.title)"' >&2
            return 1
        case 404
            echo "feedbin_add: no feed found at '$url'" >&2
            return 1
        case '*'
            echo "feedbin_add: '$url' failed (HTTP $response[-1])" >&2
            return 1
    end

    if test (count $tags) -gt 0
        feedbin_tag --tag=$tags (echo $body | jq --raw-output .feed_url)
    end
end
