# publish — put a static HTML file/folder online at https://<name>.seanix.de (laptop side).
# Server side: /usr/local/bin/site-admin (mirror: Jellyfin-Server/Server/System/site-admin).

HOST=${PUBLISH_HOST:-jellyfin-ts}   # Tailscale alias: works at home and away
ZONE=seanix.de

usage() {
  cat >&2 <<EOF
usage:
  publish -f FILE|DIR -d NAME [-p PASSWORD|-a]   put online at https://NAME.$ZONE
  publish -r -d NAME                          take a site offline (deletes it from the server)
  publish -l                                  list published sites

  -f  an .html file (served as index.html) or a folder (its contents, needs index.html)
  -d  subdomain, e.g. heizung  (or heizung.$ZONE)
  -p  optional password; browser login is then user NAME + PASSWORD
  -a  accounts: page stays public, visitors MAY log in with a seanix account (auth.seanix.de);
      /login logs in, /api/me and /api/userdata (GET/PUT JSON) store data per user
  Re-publishing the same NAME replaces the site (and its mode: omit -p/-a → public).

examples:
  publish -f index.html -d heizung -p testpassword123
  publish -f ./mysite -d demo
  publish -f game.html -d capitalquest -a
  publish -r -d heizung
EOF
  exit 2
}
err() { echo "publish: $*" >&2; echo >&2; usage; }

file="" name="" pw="" remove=0 list=0 have_p=0 accounts=0
[[ $# -gt 0 ]] || usage
while getopts ":f:d:p:arlh" o; do
  case $o in
    f) file=$OPTARG ;;
    d) name=$OPTARG ;;
    p) pw=$OPTARG; have_p=1 ;;
    a) accounts=1 ;;
    r) remove=1 ;;
    l) list=1 ;;
    h) usage ;;
    :) err "-$OPTARG needs a value" ;;
    *) err "unknown option -$OPTARG" ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 0 ]] || err "unexpected argument(s): $* — every value needs its flag (-f/-d/-p)"

if [[ $list = 1 ]]; then
  [[ -z "$file$name$pw" && $remove = 0 && $accounts = 0 ]] || err "-l takes no other options"
  exec ssh -o ConnectTimeout=15 "$HOST" sudo /usr/local/bin/site-admin list
fi

name=${name%.}; name=${name%."$ZONE"}; name=${name,,}
[[ -n "$name" ]] || err "missing -d NAME"
[[ "$name" =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]] || err "invalid name '$name' (only a-z, 0-9, '-'; no dots; e.g. -d heizung)"
case $name in watch|requests|auth|www|mail|autodiscover) err "'$name.$ZONE' is reserved";; esac

if [[ $remove = 1 ]]; then
  [[ -z "$file" && $have_p = 0 && $accounts = 0 ]] || err "-r only takes -d"
  exec ssh -o ConnectTimeout=15 "$HOST" sudo /usr/local/bin/site-admin remove "$name"
fi

[[ -n "$file" ]] || err "missing -f FILE|DIR"
[[ -e "$file" ]] || err "'$file' does not exist"
[[ $have_p = 0 || -n "$pw" ]] || err "-p is empty"
[[ $have_p = 0 || $accounts = 0 ]] || err "use either -p or -a, not both"
[[ "$pw" != *$'\n'* ]] || err "password must be a single line"
if [[ -f "$file" ]]; then
  case "${file,,}" in *.html|*.htm) ;; *) err "'$file' is not an .html file (use a folder for other files)";; esac
elif [[ -d "$file" ]]; then
  [[ -f "$file/index.html" ]] || err "folder '$file' has no index.html"
fi

mode=""; [[ $accounts = 1 ]] && mode=accounts
stage="/tmp/publish-$name"
ssh -o ConnectTimeout=15 "$HOST" "rm -rf '$stage' && mkdir -m 700 '$stage'"
if [[ -f "$file" ]]; then
  rsync -t --chmod=F644 "$file" "$HOST:$stage/index.html"
else
  rsync -rt --chmod=D755,F644 --exclude='.git' "$file/" "$HOST:$stage/"
fi
printf '%s\n' "$pw" | ssh -o ConnectTimeout=15 "$HOST" sudo /usr/local/bin/site-admin publish "$name" "$stage" ${mode:+"$mode"}

# wait for Caddy's Let's Encrypt certificate (first publish of a name takes a few seconds)
url="https://$name.$ZONE"
for _ in $(seq 1 30); do
  code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$url" || true)
  if [[ "$code" == 200 || "$code" == 401 ]]; then echo "live: $url"; exit 0; fi
  sleep 3
done
echo "published, but $url is not answering yet (certificate still pending?) — try again in a minute" >&2
exit 1
