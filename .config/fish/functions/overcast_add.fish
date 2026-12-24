# Uploads audio files to Overcast (https://overcast.fm/uploads, requires Premium).
# Works by scraping the presigned S3 form from the uploads page, posting the
# file to S3, then notifying Overcast. Based on
# https://github.com/mootcycle/overcast-upload — there is no official API.
#
# http(s) arguments are downloaded with yt-dlp first (audio extracted to mp3,
# with chapters/thumbnail/title embedded) before being uploaded like any
# other file. The video description isn't embedded — it can be forced into a
# real ID3 COMM frame (ffmpeg's mp3 muxer otherwise only writes it as a
# nonstandard TXXX frame), but Overcast doesn't show that field for
# manually-uploaded episodes either, so it's not worth the extra dependency.
#
# Password is stored in the macOS login keychain. To set it up once:
#   security add-generic-password -a stefan@vanburen.xyz -s overcast.fm -w 'YOUR_PASSWORD'
function overcast_add --description 'Uploads audio files to Overcast.'
    if test (count $argv) -eq 0
        echo "Usage: overcast_add <file or url>..." >&2
        return 1
    end

    set --local user stefan@vanburen.xyz
    set --local pass (security find-generic-password -s overcast.fm -w)
    set --local cookies (mktemp)

    set --local page (curl --fail --silent --show-error --location --compressed \
        --data-urlencode then=uploads \
        --data-urlencode email=$user \
        --data-urlencode password=$pass \
        --cookie-jar $cookies \
        https://overcast.fm/login)
    or begin
        rm -f $cookies
        return 1
    end

    set --local policy (string match --regex --groups-only 'name="policy" value="([^"]+)' -- $page)
    set --local signature (string match --regex --groups-only 'name="signature" value="([^"]+)' -- $page)
    set --local access_key (string match --regex --groups-only 'name="AWSAccessKeyId" value="([^"]+)' -- $page)
    set --local key_prefix (string match --regex --groups-only 'data-key-prefix="([^"]+)' -- $page)

    if test -z "$policy" -o -z "$signature" -o -z "$access_key" -o -z "$key_prefix"
        echo "overcast_add: login failed or the upload form changed" >&2
        rm -f $cookies
        return 1
    end

    # Report status to the terminal's tab with OSC 7501:
    # https://www.superlogical.com/rex/docs/build/program-status
    printf '\e]7501;state=working:app=overcast_add\a' >&2

    set --local status_code 0
    for arg in $argv
        set --local tmp_dir ''
        set --local files $arg
        if string match --quiet --regex '^https?://' -- $arg
            if not command --query yt-dlp
                echo "overcast_add: yt-dlp not found, can't download $arg" >&2
                set status_code 1
                continue
            end

            set tmp_dir (mktemp -d)
            echo "Downloading $arg"
            yt-dlp --no-warnings --no-playlist \
                -x --audio-format mp3 --audio-quality 0 \
                --embed-metadata --embed-chapters --embed-thumbnail \
                -o "$tmp_dir/%(title)s.%(ext)s" \
                -- $arg
            or begin
                # Substack podcast pages embed the episode's MP3 as
                # "podcast_url", so fall back to that when yt-dlp can't
                # extract the page. yt-dlp's Substack extractor fails on
                # current pages; drop this once it handles them again:
                # https://github.com/yt-dlp/yt-dlp/issues/17905
                echo "overcast_add: yt-dlp failed for $arg, looking for a podcast_url" >&2
                set --local page (curl --fail --silent --show-error --location --compressed -- $arg | string collect)
                set --local audio_url (string match --regex --groups-only '"podcast_url":("(?:[^"\\\\]|\\\\.)*")' -- $page | jq -r .)
                set --local title (string match --regex --groups-only '"title":("(?:[^"\\\\]|\\\\.)*")' -- $page | jq -r . | string replace --all / -)
                test -n "$audio_url" -a -n "$title"
                and curl --fail --silent --show-error --location --output "$tmp_dir/$title.mp3" -- $audio_url
            end
            or begin
                echo "overcast_add: couldn't download $arg" >&2
                rm -rf $tmp_dir
                set status_code 1
                continue
            end

            # One URL can yield several files, such as an X post with more
            # than one video, so upload each of them.
            set files $tmp_dir/*
            if test (count $files) -eq 0
                echo "overcast_add: yt-dlp produced no files for $arg" >&2
                rm -rf $tmp_dir
                set status_code 1
                continue
            end
        end

        for file in $files
            set --local key $key_prefix(path basename $file)
            set --local mime audio/mpeg
            if contains -- (path extension $file | string lower) .m4a .mp4
                set mime audio/mp4
            end
            # curl reads an unquoted "," in a --form file name as a separator
            # between several files, then fails to open any of them (error
            # 26), so quote the path; inside the quotes a backslash escapes the
            # next character. Every other field goes through --form-string,
            # which takes its value literally and so needs no quoting.
            set --local quoted (string replace --all '\\' '\\\\' -- $file | string replace --all '"' '\\"')
            echo "Uploading $file"
            # curl hides its progress meter when the response body goes to the
            # terminal, so send S3's (201, XML) response to /dev/null to get it.
            curl --fail --location --compressed --progress-bar --output /dev/null \
                --form-string bucket=uploads-overcast \
                --form-string key=$key \
                --form-string AWSAccessKeyId=$access_key \
                --form-string acl=authenticated-read \
                --form-string policy=$policy \
                --form-string signature=$signature \
                --form-string success_action_status=201 \
                --form-string Content-Type=$mime \
                --form "file=@\"$quoted\"" \
                --cookie $cookies \
                https://uploads-overcast.s3.amazonaws.com/
            and curl --fail --silent --show-error --location --compressed \
                --form-string key=$key \
                --cookie $cookies \
                https://overcast.fm/podcasts/upload_succeeded >/dev/null
            and echo "Uploaded $file"
            or set status_code 1
        end

        if test -n "$tmp_dir"
            rm -rf $tmp_dir
        end
    end

    rm -f $cookies
    if test $status_code -eq 0
        printf '\e]7501;state=done:app=overcast_add\a' >&2
    else
        printf '\e]7501;state=error:app=overcast_add\a' >&2
    end
    return $status_code
end

# Prefer .mp3 files, but still allow completing to any file.
complete -c overcast_add -k -a '(__fish_complete_suffix .mp3)'
