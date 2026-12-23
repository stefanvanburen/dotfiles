function twitter_add --description 'Subscribes to Twitter/X users in Feedbin via Stream Spigot, tagged twitter.'
    set --local status_code 0
    for arg in $argv
        set --local username (string replace --regex '^(https?://)?(www\.|mobile\.)?(x|twitter)\.com/' '' -- $arg \
            | string replace --regex '[/?#].*$' '' \
            | string trim --left --chars @)
        set --local feed_url "https://www.streamspigot.com/tweeter-feeder/feed?usernames=$username"

        feedbin_add $feed_url
        and feedbin_tag --tag twitter $feed_url
        or set status_code 1
    end
    return $status_code
end
