#!/bin/sh

# Both feeds are normalized to units of each currency per one common base.
currencies='["USD","EUR","RUB","UAH","BYN","KZT","TRY"]'
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell-launcher"
cache="$cache_dir/currency-rates.json"

if [ -r "$cache" ]; then
    jq -c . "$cache" 2>/dev/null
fi

request() {
    curl --disable --silent --fail --connect-timeout 2 --max-time 4 "$1"
}

normalize() {
    jq -ce --argjson currencies "$currencies" "$1
        | select(all(\$currencies[]; . as \$code | \$rates[\$code].rate | type == \"number\" and . > 0))" 2>/dev/null
}

fresh=$(request 'https://api.frankfurter.dev/v2/rates?base=usd&quotes=eur,rub,uah,byn,kzt,try' |
    normalize '
        (reduce .[] as $row ({USD:{rate:1,date:""}};
            .[$row.quote] = {rate:$row.rate,date:$row.date})) as $rates
        | {source:"Frankfurter", rates:$rates}')
if [ -z "$fresh" ]; then
    fresh=$(request 'https://api.nbrb.by/exrates/rates?periodicity=0' |
        normalize '
            (.[0].Date[0:10]) as $date
            | (reduce .[] as $row ({BYN:{rate:1,date:$date}};
                .[$row.Cur_Abbreviation] = {rate:($row.Cur_Scale / $row.Cur_OfficialRate),date:$date})) as $rates
            | {source:"НБРБ", rates:($rates | with_entries(select(.key as $code | $currencies | index($code))))}')
fi

[ -n "$fresh" ] || exit 1
printf '%s\n' "$fresh"

# Keep the previous snapshot intact if the write is interrupted.
umask 077
mkdir -p -- "$cache_dir" || exit 0
staged=$(mktemp "$cache_dir/.rates.XXXXXX") || exit 0
trap 'rm -f -- "$staged"' EXIT
if printf '%s\n' "$fresh" > "$staged"; then
    mv -f -- "$staged" "$cache"
fi
