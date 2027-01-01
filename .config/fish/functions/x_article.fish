# The API is FxEmbed's: https://github.com/FxEmbed/FxEmbed
function x_article --description 'Prints the X (Twitter) article in a post, or in the post it quotes.'
    set --local id (string match --regex --groups-only '(?:^|/status/)(\d+)(?:$|[/?#])' -- $argv[1])
    if test (count $argv) -ne 1; or test -z "$id"
        echo "Usage: x_article <post-url|post-id>" >&2
        return 1
    end

    set --local response (curl --fail --silent --show-error --location --max-time 30 https://api.fxtwitter.com/status/$id)
    or return 1

    set --local article (string join \n -- $response | jq --compact-output --exit-status ".tweet | .article // .quote.article")
    or begin
        echo "x_article: no article found in post $id" >&2
        return 1
    end
    set --local markdown (printf '%s' $article | jq --raw-output '(.media_entities // [] | map({key: .media_id, value: .media_info.original_img_url}) | from_entries) as $images
        | (.content.entityMap | map({key, value: .value.data}) | from_entries) as $entities
        | "# \(.title)\n",
          (.content.blocks[]
            | if .type == "atomic" then
                $entities[.entityRanges[].key | tostring]
                | .caption as $caption
                | (.mediaItems[]? | $images[.mediaId] // empty | "![\($caption // "")](\(.))"),
                  (.tweetId // empty | "https://x.com/i/status/\(.)")
              else .text end
            | . + "\n")' | string collect)

    if isatty stdout
        printf '%s\n' $markdown | GLOW_LOADREMOTEIMAGES=true glow -
    else
        printf '%s\n' $markdown
    end
end
