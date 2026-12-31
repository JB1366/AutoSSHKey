#!/bin/sh

#═════════════════════════════════════════════════════════════#
#                                                             #
#              █████╗ ██╗   ██╗████████╗ ██████╗              #
#             ██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗             #
#             ███████║██║   ██║   ██║   ██║   ██║             #
#             ██╔══██║██║   ██║   ██║   ██║   ██║             #
#             ██║  ██║╚██████╔╝   ██║   ╚██████╔╝             #
#             ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝              #
#                                                             #
#  ███████╗███████╗██╗  ██╗        ██╗  ██╗███████╗██╗   ██╗  #
#  ██╔════╝██╔════╝██║  ██║        ██║ ██╔╝██╔════╝╚██╗ ██╔╝  #
#  ███████╗███████╗███████║ █████╗ █████╔╝ █████╗   ╚████╔╝   #
#  ╚════██║╚════██║██╔══██║ ╚════╝ ██╔═██╗ ██╔══╝    ╚██╔╝    #
#  ███████║███████║██║  ██║        ██║  ██╗███████╗   ██║     #
#  ╚══════╝╚══════╝╚═╝  ╚═╝        ╚═╝  ╚═╝╚══════╝   ╚═╝     #
#                                                             #
#    Copyright (c) 2026-2027 JB_1366 - All Rights Reserved    #
#            https://github.com/JB1366/AutoSSHKey             #
#                                                             #
#═════════════════════════════════════════════════════════════#

SCRIPT_VERSION="1.2.8"
INSTALL_DIR="/jffs/addons/AutoSSHKey"
REPORT_SCRIPT="$INSTALL_DIR/autosshkey.sh"
CONFIG="$INSTALL_DIR/webui.conf"
if [ -f "$CONFIG" ]; then . "$CONFIG"; fi
export PATH="/usr/sbin:/usr/bin:/sbin:/bin:$PATH"
unset LD_LIBRARY_PATH

show_header() {
    clear; menu_vars
    #════════════════════════════════════════════════════════════════════#
    echo -e "                                                            "
    echo -e "              █████╗ ██╗   ██╗████████╗ ██████╗             "
    echo -e "             ██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗            "
    echo -e "             ███████║██║   ██║   ██║   ██║   ██║            "
    echo -e "             ██╔══██║██║   ██║   ██║   ██║   ██║            "
    echo -e "             ██║  ██║╚██████╔╝   ██║   ╚██████╔╝            "
    echo -e "             ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝             "
    echo -e "                                                            "
    echo -e "  ███████╗███████╗██╗  ██╗        ██╗  ██╗███████╗██╗   ██╗ "
    echo -e "  ██╔════╝██╔════╝██║  ██║        ██║ ██╔╝██╔════╝╚██╗ ██╔╝ "
    echo -e "  ███████╗███████╗███████║ █████╗ █████╔╝ █████╗   ╚████╔╝  "
    echo -e "  ╚════██║╚════██║██╔══██║ ╚════╝ ██╔═██╗ ██╔══╝    ╚██╔╝   "
    echo -e "  ███████║███████║██║  ██║        ██║  ██╗███████╗   ██║    "
    echo -e "  ╚══════╝╚══════╝╚═╝  ╚═╝        ╚═╝  ╚═╝╚══════╝   ╚═╝    "
    echo -e "                                                            "
    echo -e "  $JB_1366                                                  "
    echo -e "           $JB1366                                          "
    echo -e "                                                            "
    printh  "       $PRODID"                                "$FWID       "
    #════════════════════════════════════════════════════════════════════#
}

install_menu() {
	while true; do
		show_header
        printb "╔═════════════════════════════════════════════════════════╗"
		check_version
		printb "╠═════════════════════════════════════════════════════════╣"
		printr "  SSH-Key: $KEY"                             "Port: $PORT  "
		printb "╠═════════════════════════════════════════════════════════╣"
		printm "$VERIFY  "                                       "right"
        printm "  $N1  Install/Update"
        printm "  $N2  Uninstall"
        printm "  $N3  Generate RSA Keys & Provision AiMesh Nodes"
        printm "  $N4  Remove RSA Keys"
        printm "  $N5  View Authorized Keys"
        printm "  $N6  View Known Hosts"
        printm "  $N7  Node Authentication"
        printm ""
        printb "╚═════════════════════════════════════════════════════════╝"
        printf "%b" "$menu_buffer"
        while true; do
            printf "\n$NC Selection [${BL}E$NC=Exit]: "
            read -r choice
            case "$choice" in
                1) do_install; break ;;
				2|3|4|5|6|7|dev)
                    froze || continue
                    case "$choice" in
                        2) do_uninstall ;;
                        3) ssh_keys; exit 0 ;;
                        4) del_ssh_keys ;;
                        5) echo -e "\n$BL════════════════════ Authorized Keys ══════════════════════$NC\n"
                            if [ -f "/root/.ssh/authorized_keys" ]; then
                                tr '>' '\n' < /root/.ssh/authorized_keys
                            else
                                echo -e "$YL[!] File not found.$NC"
                            fi
                            echo -e "\n\n$BL═══════════════════════════════════════════════════════════$NC"
                            pause
                            ;;
                        6) echo -e "\n$BL══════════════════════ Known Hosts ════════════════════════$NC\n"
                            if [ -f "/jffs/.ssh/known_hosts" ]; then
                                cat /jffs/.ssh/known_hosts
                            else
                                echo -e "$YL[!] File not found.$NC"
                            fi
                            echo -e "\n$BL═══════════════════════════════════════════════════════════$NC"
                            pause
                            ;;
                        7) node_auth ;;
                        dev) set_github_branch ;;
                    esac
                    break ;;
                e|E) clear; hasta; exit 0 ;;
                *) freeze 2; continue ;;

            esac
        done
    done
}

check_version() {
    local mode="$1" version_cmp=""
    froze() { return 0; }
    if [ ! -f "$REPORT_SCRIPT" ]; then
        STATE="NOT_INSTALLED"; N1="$BL(1)"
        froze() { freeze 2; return 1; }
    elif [ -z "$REMOTE_VERSION" ]; then
        STATE="OFFLINE"
    else
        version_cmp=$(version_compare "$SCRIPT_VERSION" "$REMOTE_VERSION")
        case "$version_cmp" in -1|0|1) ;; *) version_cmp=0 ;; esac
        if [ "$version_cmp" -gt 0 ]; then
            STATE="UP_TO_DATE"
        elif [ "$version_cmp" -lt 0 ]; then
            STATE="OUTDATED"
        elif [ -n "$REMOTE_HASH" ] && [ "$LOCAL_HASH" != "$REMOTE_HASH" ]; then
            STATE="HASH_DIFF"
        else
            STATE="UP_TO_DATE"
        fi
    fi
    case "$mode" in
        do_install)
            case "$STATE" in
                OFFLINE)
                    echo -e "\n$RD[!] Github Offline.$NC\n"
                    UP="try again later?" ;;
                OUTDATED)
                    echo -e "\n$GR[i] A new version (${WH}v$REMOTE_VERSION$GR) is available!$NC\n"
                    UP="update version?" ;;
                HASH_DIFF)
                    echo -e "\n$GR[i] There is a Hash Update for (${WH}v$SCRIPT_VERSION$DEV$GR).$NC\n"
                    UP="update Hash?" ;;
                UP_TO_DATE|*)
                    echo -e "\n$GR[i] You are already on the latest version (${WH}v$SCRIPT_VERSION$DEV$GR).$NC\n"
                    UP="reinstall/overwrite anyway?" ;;
            esac
            ;;
        *)
             case "$STATE" in
                OFFLINE)
                    printr " $STATUS $RD[Offline]" "[GitHub Unreachable]  " ;;
                NOT_INSTALLED)
                    printr " $STATUS $GR[Not Installed]$NC" "Latest Available:$GR v$REMOTE_VERSION$NC  " ;;
                OUTDATED)
                    printr " $STATUS $GR[New ${WH}v$REMOTE_VERSION$GR Available]" "$CURRENT  " ;;
                HASH_DIFF)
                    printr " $STATUS $GR[Hash Update Available]" "$CURRENT  " ;;
                UP_TO_DATE|*)
                    printr " $STATUS $GR[Up to date]" "$CURRENT  " ;;
            esac
            ;;
    esac
}

version_compare() {
    awk -v left="$1" -v right="$2" '
        function num(part) { return (part ~ /^[0-9]+$/) ? part + 0 : 0 }
        BEGIN {
            lc = split(left, L, "."); rc = split(right, R, ".")
            max = (lc > rc) ? lc : rc
            for (i = 1; i <= max; i++) {
                lv = (i <= lc) ? num(L[i]) : 0
                rv = (i <= rc) ? num(R[i]) : 0
                if (lv < rv) { print -1; exit }
                if (lv > rv) { print 1; exit }
            }
            print 0
        }'
}

printm() {
    local box_color="$BL"
    local text="$1"
    local align="${2:-left}"
    local esc=$(printf '\033')
    local plain=$(printf "%b" "$text" | sed "s/${esc}\[[0-9;]*m//g")
    local len=${#plain}
    local pad=$((MB - len))
    [ "$pad" -lt 0 ] && pad=0
    local lpad=0
    local rpad=0
    if [ "$align" = "center" ]; then
        lpad=$((pad / 2))
        rpad=$((pad - lpad))
    elif [ "$align" = "right" ]; then
        lpad="$pad"
        rpad=0
    else
        rpad="$pad"
    fi
    local line="${box_color}║$NC"
    local i=0
    while [ "$i" -lt "$lpad" ]; do
        line="${line} "
        i=$((i + 1))
    done
    line="${line}${text}"
    i=0
    while [ "$i" -lt "$rpad" ]; do
        line="${line} "
        i=$((i + 1))
    done
    local line="${line}${box_color}║$NC\n"
    menu_buffer="${menu_buffer}${line}"
}

printb() {
    menu_buffer="${menu_buffer}$BL$1$NC\n"
}

printr() {
    local box_color="$BL"
    local left_text="$1"
    local right_text="$2"
    local esc=$(printf '\033')
    local plain_l=$(printf "%b" "$left_text" | sed "s/${esc}\[[0-9;]*m//g")
    local plain_r=$(printf "%b" "$right_text" | sed "s/${esc}\[[0-9;]*m//g")
    local used=$((${#plain_l} + ${#plain_r}))
    local gap=$((MB - used))
    [ "$gap" -lt 0 ] && gap=0
    local spaces=""
    local i=0
    while [ "$i" -lt "$gap" ]; do
        spaces="${spaces} "
        i=$((i + 1))
    done
    menu_buffer="${menu_buffer}${box_color}║$NC${left_text}${spaces}${right_text}${box_color}║$NC\n"
}

printh() {
    local MB=$((MB + 2))
    local left_text="$1"
    local right_text="$2"
    local esc=$(printf '\033')
    local plain_l=$(printf "%b" "$left_text" | sed "s/${esc}\[[0-9;]*m//g")
    local plain_r=$(printf "%b" "$right_text" | sed "s/${esc}\[[0-9;]*m//g")
    local used=$((${#plain_l} + ${#plain_r}))
    local gap=$((MB - used))
    [ "$gap" -lt 0 ] && gap=0
    local spaces=""
    local i=0
    while [ "$i" -lt "$gap" ]; do
        spaces="${spaces} "
        i=$((i + 1))
    done
    menu_buffer="${menu_buffer}${left_text}${spaces}${right_text}\n"
}

get_main_fw() {
    prodid=$(nvram get productid)
    firmver="$(nvram get firmver | tr -d '.')"
    buildno="$(nvram get buildno)"
    extendno="$(nvram get extendno)"
    extendno="${extendno%%-*}"
    fwVersion="${firmver}.${buildno}_${extendno}"
}

menu_vars() {
    if [ -f "$CONFIG" ]; then . "$CONFIG"; fi
	trap 'printf "\033[0m"' 0; trap 'exit 130' INT TERM HUP

    UL='\033[4m'; WH='\e[1;37m'; YL='\033[0;33m'; NC='\033[0m'
    BL='\033[38;5;39m'; GR='\033[0;32m'; RD='\033[0;31m'

    PRODID="${B_COLOR}Router: ${NC}${prodid}"
    FWID="${B_COLOR}FW:${NC} ${fwVersion}"

    JB_1366="$NC Copyright (c) 2026-2027 JB_1366 - All Rights Reserved"
    JB1366="$GR${UL}https://github.com/JB1366/AutoSSHKey$NC"

	for i in 0 1 2 3 4 5 6 7; do eval "N${i}=\"\$BL(${i})\$NC\""; done
	for i in E C R; do eval "L${i}=\"\$BL(${i})\$NC\""; done

    SS_FILE="/jffs/scripts/services-start"
    PROFILE_ADD="/jffs/configs/profile.add"

    menu_buffer=""; MB="57"; echo -e "$BL"
    PORT="$GR$SSH_PORT$NC"
    ON="${GR}ON$NC"; OFF="${RD}OFF$NC"

    STATUS="$NC STATUS:"
    CURRENT="$NC CURRENT:$GR v$SCRIPT_VERSION$DEV$NC"
    case "$SSH_KEY" in "") KEY="${RD}NO$NC" ;; *) KEY="${GR}YES$NC" ;; esac

    BN="$GR$BRANCH_NAME$NC"
}

ssh_init() {
	NODE_USER=$(nvram get http_username)
	SSH_PORT=$(nvram get sshd_port)
	if [ -f "/root/.ssh/id_dropbear" ]; then
        SSH_KEY="/root/.ssh/id_dropbear"
	else
        SSH_KEY=""
    fi
}

wr_curl() {
    local url="$1" out="$2" max_t="${3:-25}" rc=0
    curl -sfL --connect-timeout 10 --max-time "$max_t" --retry 3 --retry-delay 1 "$url" -o "$out" 2>/dev/null
    rc=$?
    if [ "$rc" -ne 0 ] || [ ! -s "$out" ]; then
        curl -4 -sfL --connect-timeout 10 --max-time "$max_t" --retry 2 --retry-delay 1 "$url" -o "$out" 2>/dev/null
        rc=$?
    fi
    if [ "$rc" -eq 0 ] && [ ! -s "$out" ]; then
        return 1
    fi
    return "$rc"
}

do_hash_check() {
    local file="$1" hash=""
    [ -f "$file" ] || return 1
    hash=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    [ "${#hash}" -eq 64 ] || hash=$(busybox sha256sum "$file" 2>/dev/null | awk '{print $1}')
    [ "${#hash}" -eq 64 ] || hash=$(openssl dgst -sha256 "$file" 2>/dev/null | awk '{print $NF}')
    [ "${#hash}" -eq 64 ] || return 1
    printf '%s\n' "$hash"
}

get_github_source() {
    case "${BRANCH:-0}" in
        1)
            BRANCH_NAME="Development"; DEV="D"
            GITHUB="https://raw.githubusercontent.com/JB1366/AutoSSHKey/Development/autosshkey.sh"
            ;;
        *)
            BRANCH_NAME="main"; DEV=""
            GITHUB="https://github.com/JB1366/AutoSSHKey/releases/latest/download/autosshkey.sh"
            ;;
    esac
    BN="$GR$BRANCH_NAME$NC"
}

check_github() {
    local remote_tmp rc=1 curl_rc=0

    get_github_source
    remote_tmp="/tmp/as_remote.$$.tmp"
    REMOTE_VERSION=""; LOCAL_HASH=""; REMOTE_HASH=""

    if [ "${WR_JUST_UPDATED:-0}" = "1" ]; then
        unset WR_JUST_UPDATED
        REMOTE_VERSION="$SCRIPT_VERSION"
        LOCAL_HASH="same"; REMOTE_HASH="same"
        return 0
    fi

    if wr_curl "$GITHUB" "$remote_tmp" 10; then
        REMOTE_VERSION=$(awk -F'"' '/^SCRIPT_VERSION="/ { gsub(/[^0-9.]/, "", $2); print $2; exit }' "$remote_tmp")
        if [ -n "$REMOTE_VERSION" ]; then
            rc=0
            if [ -f "$REPORT_SCRIPT" ]; then
                if [ -x /usr/bin/cmp ] || [ -x /opt/bin/cmp ]; then
                    if cmp -s "$REPORT_SCRIPT" "$remote_tmp" >/dev/null 2>&1; then
                        LOCAL_HASH="same"; REMOTE_HASH="same"
                    else
                        LOCAL_HASH="local"; REMOTE_HASH="remote"
                    fi
                else
                    LOCAL_HASH=$(do_hash_check "$REPORT_SCRIPT" 2>/dev/null)
                    REMOTE_HASH=$(do_hash_check "$remote_tmp" 2>/dev/null)
                    if [ -z "$LOCAL_HASH" ] || [ -z "$REMOTE_HASH" ]; then
                        LOCAL_HASH=""; REMOTE_HASH=""
                    fi
                fi
            fi
        fi
    else
        curl_rc=$?
        sys_log "GitHub check failed (curl exit $curl_rc): $GITHUB"
    fi

    rm -f "$remote_tmp"
    return "$rc"
}

releasepubkeys() {
    cat <<'AUTOSSHKEYKEYS'
-----BEGIN PUBLIC KEY-----
MIGbMBAGByqGSM49AgEGBSuBBAAjA4GGAAQAoOoE7q2rxj0vxlw7pPOcZyDaPDUd
hVwKyPvfLhI/QZowc0ALmSISRSY1xrqWuQ5RRX57g6qVpxXNcdORCLE+f0QAtzyP
hsjoX3sazro6oyWyb+vlyMlKZO3SGEUbc5P4cV4yewTdQFWdSH3/nb2vLIGzVWWW
/gAN0MhX0kG7h5w8Ezk=
-----END PUBLIC KEY-----
-----BEGIN PUBLIC KEY-----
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
YjQcb5Yd43aAehO0MriT+EyY5xr54w==
-----END PUBLIC KEY-----
AUTOSSHKEYKEYS
}

get_openssl() {
    local b
    openssl_paths="/usr/sbin/openssl /usr/bin/openssl /opt/bin/openssl"
    for b in $openssl_paths; do
        [ -x "$b" ] && { echo "$b"; return 0; }
    done
    return 1
}

releasesigverify() {
    local f="$1" t="$2" keys="$3" want="$4" d="/tmp/relsig.$$"
    local o b n e last start i k kind tag kt txt dg po rc=1 h=0 clok=0 pqt=0 pb ps ok=1 hd
    relsigfp=""; relsigpqfp=""; relsigpq=0; relsigpqkind=""
    relsigsigned=""; relsigerr=""; relsigfile=""; relsigproject=""

    rm -rf "$d"
    mkdir -p "$d" || { relsigerr="could not create $d"; return 1; }

    if [ -z "$keys" ]; then
        keys="$d/keys"
        releasepubkeys > "$keys"
    fi

    grep -q '^-----BEGIN PUBLIC KEY-----$' "$keys" 2>/dev/null || { relsigerr="this copy holds no release key"; rm -rf "$d"; return 4; }

    case "$t" in asp|htm|html) h=1 ;; esac

    n="$(grep -n '^#-----BEGIN SIGNATURE-----$' "$f" 2>/dev/null | head -n 1 | cut -d: -f1)"
    last="$(grep -c '' "$f" 2>/dev/null)"

    if [ -n "$n" ]; then
        e=$((n - 1 - h))
    else
        e="${last:-0}"
    fi

    if [ "$h" -eq 1 ] && [ "$e" -ge 1 ]; then
        if [ "$(sed -n "${e}p" "$f")" = "-->" ]; then
            e=$((e - 1))
        else
            e=0
        fi
    fi

    tag=""
    if [ "$e" -ge 1 ]; then
        tag="$(sed -n "${e}p" "$f" | sed -n 's/^#-----END \([A-Za-z0-9-]*\) SIGNATURE-----$/\1/p')"
    fi

    [ -n "$n" ] || [ -n "$tag" ] || { relsigerr="it has no release signature"; rm -rf "$d"; return 3; }

    o="$(get_openssl)" || { relsigerr="no openssl here can check it"; rm -rf "$d"; return 2; }
    for b in $openssl_paths; do
        [ -x "$b" ] && "$b" list -signature-algorithms 2>/dev/null | grep -qF -- "${tag:-ML-DSA-}" && { o="$b"; break; }
    done

    relsigerr="its signature block is damaged or followed by other content"
    : > "$d/body"

    if [ -n "$n" ]; then
        start=$((n - h)); ok=0
        if [ "$start" -ge 1 ]; then
            head -n "$((start - 1))" "$f" > "$d/body"
            tail -n "+$start" "$f" > "$d/block"

            if [ "$h" -eq 1 ]; then
                if [ "$(head -n 1 "$d/block")" = "<!--" ] && [ "$(tail -n 1 "$d/block")" = "-->" ]; then
                    sed '1d;$d' "$d/block" > "$d/inner"
                fi
            else
                cp "$d/block" "$d/inner"
            fi

            if [ -s "$d/inner" ] && ! grep -qv '^#' "$d/inner" && [ "$(tail -n 1 "$d/inner")" = "#-----END SIGNATURE-----" ] && cat "$d/body" "$d/block" | cmp -s - "$f"; then
                sed '1d;$d;s/^#//' "$d/inner" | "$o" base64 -d > "$d/sig" 2>/dev/null
                if [ -s "$d/sig" ]; then
                    ok=1
                fi
            fi
        fi
    fi

    cp "$d/body" "$d/pqbody"

    if [ "$ok" -eq 1 ] && [ -n "$tag" ]; then
        ok=0
        pb="$(head -n "$e" "$f" | grep -n "^#-----BEGIN $tag SIGNATURE-----\$" | tail -n 1 | cut -d: -f1)"
        ps="${pb:-0}"

        if [ "$h" -eq 1 ]; then
            if [ "$ps" -gt 1 ] && [ "$(sed -n "$((ps - 1))p" "$f")" = "<!--" ]; then
                ps=$((ps - 1))
            else
                ps=0
            fi
        fi

        if [ "$ps" -ge 1 ] && ! sed -n "${pb},${e}p" "$f" | grep -qv '^#'; then
            head -n "$((ps - 1))" "$f" > "$d/pqbody"
            sed -n "$((pb + 1)),$((e - 1))p" "$f" | sed 's/^#//' | "$o" base64 -d > "$d/pqsig" 2>/dev/null
            if [ -s "$d/pqsig" ]; then
                ok=1
            fi
        fi
    fi

    if [ "$ok" -eq 1 ]; then
        awk -v d="$d" '/^-----BEGIN PUBLIC KEY-----$/ { c++ } c { print > (d "/k" c) }' "$keys"
        relsigerr="its signature does not match: it was changed after signing, or was not signed with the release key"

        for i in 1 2 3 4 5 6 7 8; do
            k="$d/k$i"
            [ -s "$k" ] || break
            txt="$("$o" pkey -pubin -in "$k" -text -noout 2>/dev/null)" || continue

            case "$txt" in
                ML-DSA-*|SLH-DSA-*) kind=pq; kt="${txt%% *}" ;;
                *Modulus*) kind=rsa ;;
                *P-384*|*secp384r1*) kind=p384 ;;
                *P-521*|*secp521r1*) kind=p521 ;;
                *) kind=ec ;;
            esac

            if [ "$kind" = "pq" ]; then
                pqt=1
                if [ "$relsigpq" != "1" ] && [ "$kt" = "$tag" ] && [ -s "$d/pqsig" ] && "$o" pkeyutl -verify -pubin -inkey "$k" -rawin -in "$d/pqbody" -sigfile "$d/pqsig" >/dev/null 2>&1; then
                    relsigpq=1; relsigpqkind="$kt"
                    relsigpqfp="$("$o" pkey -pubin -in "$k" -outform DER 2>/dev/null | "$o" dgst -sha256 2>/dev/null | tr -d '\r' | sed 's/.*= *//')"
                fi
                continue
            fi

            [ "$clok" -eq 1 ] || [ ! -s "$d/sig" ] && continue

            dg="sha256"; po=""
            if [ "$kind" = "p384" ]; then
                dg="sha384"
            fi
            if [ "$kind" = "p521" ]; then
                dg="sha512"
            fi
            if [ "$kind" = "rsa" ]; then
                po="-sigopt rsa_padding_mode:pss -sigopt rsa_pss_saltlen:32"
            fi

            if "$o" dgst -"$dg" -verify "$k" $po -signature "$d/sig" "$d/body" >/dev/null 2>&1; then
                clok=1
                relsigfp="$("$o" pkey -pubin -in "$k" -outform DER 2>/dev/null | "$o" dgst -sha256 2>/dev/null | tr -d '\r' | sed 's/.*= *//')"
            fi
        done

        if [ -n "$n" ] && [ "$clok" -ne 1 ]; then
            rc=1
        elif [ "$pqt" -eq 1 ] && [ "$relsigpq" != "1" ]; then
            rc=1; relsigerr="its post-quantum signature is missing or does not match"
        elif [ -z "$n" ] && [ "$relsigpq" != "1" ]; then
            rc=2; relsigerr="its only signature is post-quantum ($tag), which needs OpenSSL 3.5 or later"
        else
            rc=0; relsigerr=""
            if [ -z "$n" ]; then
                relsigfp="$relsigpqfp"
            fi
        fi

        if [ "$rc" -eq 0 ]; then
            relsigsigned="$(tail -n 1 "$d/pqbody" | tr -d '\r' | sed -n 's/^#Signed: \(.*\)$/\1/p; s/^<!-- Signed: \(.*\) -->$/\1/p')"
            hd="$(tail -n 2 "$d/pqbody" | head -n 1 | tr -d '\r' | sed -n 's/^#Signature: \(sigmon\/[0-9][0-9]* .*\)$/\1/p; s/^<!-- Signature: \(sigmon\/[0-9][0-9]* .*\) -->$/\1/p')"
            relsigfile="$(printf '%s\n' "$hd" | sed -n 's/.* file=\([^ ]*\).*/\1/p')"
            relsigproject="$(printf '%s\n' "$hd" | sed -n 's/.* project=\([^ ]*\).*/\1/p')"

            if [ -n "$want" ] && [ "$relsigfile" != "$want" ]; then
                rc=1; relsigerr="it was signed as $relsigfile, not $want"
                if [ -z "$relsigfile" ]; then
                    relsigerr="its signature does not name the file it was signed for, so it can't be taken as $want"
                fi
            fi
        fi

        if [ "$rc" -ne 0 ]; then
            relsigfp=""; relsigpqfp=""; relsigpq=0; relsigpqkind=""; relsigsigned=""; relsigfile=""; relsigproject=""
        fi
    fi

    rm -rf "$d"
    return "$rc"
}

do_sig_verify_header() {
    local TARGET_SCRIPT="${1:-$REPORT_SCRIPT}"
    local RC=1

    # [$1=file] [$2=sh|asp] [$3=key file] [$4=file name it must be signed as] returns
    # [0-valid] [1-not valid] [2-can't check here] [3-no signature] [4-no key]
    releasesigverify "$TARGET_SCRIPT" sh "" "$(basename "$TARGET_SCRIPT")"

    RC=$?
    case "$RC" in
        0)  if [ "${relsigpq:-0}" -eq 1 ]; then
                VERIFY="$GR✓ECDSA P-521 $BL✓${relsigpqkind:-ML-DSA-87} Verified$NC"
            else
                VERIFY="$GR✓ECDSA P-521 Verified$NC"
            fi
            return 0
            ;;
        1)  VERIFY="$RD✕ Verification Failed ($RC)$NC"; return 1 ;;
        2)  VERIFY="$YL⚠ PQ Check Unavailable ($RC)$NC"; return 1 ;;
        3)  VERIFY="$RD✕ Unsigned ($RC)$NC"; return 1 ;;
        4)  VERIFY="$YL⚠ No Release Key ($RC)$NC"; return 1 ;;
        *)  VERIFY="$RD✕ Signatures Failed ($RC)$NC"; return 1 ;;
    esac
}

do_install() {
	if [ "$(nvram get jffs2_scripts)" != "1" ]; then
        echo -e "$RD[!] ERROR: JFFS custom scripts not enabled.$NC"
        pause; return 1
    fi

    mkdir -p "$INSTALL_DIR" 2>/dev/null
    if [ ! -f "$CONFIG" ]; then touch "$CONFIG"; fi

	local is_update=0
	if [ -f "$REPORT_SCRIPT" ]; then is_update=1; fi
	if [ "$is_update" = "1" ]; then
        while true; do
            check_version do_install
            printf "Do you want to $UP (y/n): "; read -r update
            case "$update" in y|Y) break ;; n|N) return ;; *) freeze 4 ;; esac
        done
    fi

    echo -e "\n$GR[+] Downloading latest version (${NC}v$REMOTE_VERSION$GR)$NC"
    do_update || return 1

	if [ "$is_update" = "1" ]; then
		echo -e "\n$BL[✓] Auto SSH-Key successfully installed.$NC"
		send_counter update
        printf "\nPress $BL[Enter]$NC to apply changes & restart script..."
        read -r discard
        sys_log "(v$REMOTE_VERSION) successfully installed."
		export WR_JUST_UPDATED=1
        exec "$REPORT_SCRIPT" install "$@"
		echo -e "$RD[!]Error: Failed to restart script!$NC" >&2; exit 1
	fi

    echo -e "\n$GR[+] Processing Auto SSH-Key Files...$NC\n"

    mkdir -p "$(dirname "$PROFILE_ADD")"
    [ ! -f "$PROFILE_ADD" ] && touch "$PROFILE_ADD"
    if ! grep -q "alias as=" "$PROFILE_ADD" 2>/dev/null; then
        echo "alias as=\"$REPORT_SCRIPT\" # added by Auto SSH-Key" >> "$PROFILE_ADD"
        echo -e "\n$GR[+] Adding alias 'as' to $PROFILE_ADD$NC"
    fi

    if [ -f "$SSH_KEY" ]; then
        node_auth
	else
        ssh_keys || return 1
    fi

    SCRIPT_VERSION="$REMOTE_VERSION"
    send_counter install
    sys_log "(v$REMOTE_VERSION) successfully installed."
    echo -e "$GR[✓] SUCCESS: Installation complete!$NC"
	pause
    export WR_JUST_UPDATED=1
    exec "$REPORT_SCRIPT" install "$@"
    echo -e "$RD[!]Error: Failed to restart script!$NC" >&2; exit 1
}

do_update() {
    local TEMP_SCRIPT="/tmp/autosshkey.sh"
    local rc=1

    if wr_curl "$GITHUB" "$TEMP_SCRIPT" 30; then
        # [$1=file] [$2=sh|asp] [$3=key file] [$4=file name it must be signed as] returns
        # [0-valid] [1-not valid] [2-can't check here] [3-no signature] [4-no key]
        releasesigverify "$TEMP_SCRIPT" "sh" "" "autosshkey.sh"

        rc=$?
        case "$rc" in
            0)  echo -e "\n$GR  [✓] ECDSA P-521 Verified.$NC"
                [ "${relsigpq:-0}" -eq 1 ] && echo -e "$BL  [✓] ${relsigpqkind:-PQ} Verified.$NC"

                REMOTE_VERSION=$(awk -F'"' '/^SCRIPT_VERSION="/ { gsub(/[^0-9.]/, "", $2); print $2; exit }' "$TEMP_SCRIPT")
                cp "$TEMP_SCRIPT" "${REPORT_SCRIPT}.tmp" && mv -f "${REPORT_SCRIPT}.tmp" "$REPORT_SCRIPT"
                rm -f "$TEMP_SCRIPT"
                chmod 755 "$REPORT_SCRIPT" 2>/dev/null
                return 0
                ;;
            1)  echo -e "\n$RD[!] Signature verification failed ($rc): ${relsigerr:-signature mismatch or damaged block}.$NC" ;;
            2)  echo -e "\n$YL[!] Cannot verify update ($rc): ${relsigerr:-Requires OpenSSL 3.5+ for ML-DSA-87}.$NC" ;;
            3)  echo -e "\n$RD[!] Unsigned update ($rc): ${relsigerr:-No Embedded Release Signature}.$NC" ;;
            4)  echo -e "\n$YL[!] Cannot verify update ($rc): ${relsigerr:-this copy holds no release key}.$NC" ;;
            *)  echo -e "\n$RD[!] Signature verification failed ($rc): ${relsigerr:-Untrusted or Altered}$NC" ;;
        esac

        rm -f "$TEMP_SCRIPT"
        [ -t 0 ] && pause
        return 1
    else
        rm -f "$TEMP_SCRIPT" "$TEMP_SIG" "$TEMP_SIG2"
        if [ ! -f "$0" ]; then
            echo -e "$RD[!] Download failed. Aborting installation.$NC"
            return 1
        fi

        local CURRENT_PATH TARGET_PATH
        CURRENT_PATH=$(readlink -f "$0" 2>/dev/null || echo "$0")
        TARGET_PATH=$(readlink -f "$REPORT_SCRIPT" 2>/dev/null || echo "$REPORT_SCRIPT")

        if [ "$CURRENT_PATH" != "$TARGET_PATH" ]; then
            echo -e "\n$GR[+] GitHub unreachable. Installing current local copy...$NC"
            cp "$0" "${REPORT_SCRIPT}.tmp" && mv -f "${REPORT_SCRIPT}.tmp" "$REPORT_SCRIPT"
            chmod 755 "$REPORT_SCRIPT" 2>/dev/null
            [ -t 0 ] && pause
            return 0
        else
            echo -e "\n$YL[!] GitHub unreachable and script is already in place.$NC"
            [ -t 0 ] && pause
            return 1
        fi
    fi
}

ScriptUpdateFromAMTM() {
    doScriptUpdateFromAMTM=true
    if [ "$doScriptUpdateFromAMTM" != "true" ]; then
        printf "Automatic updates via AMTM are currently disabled."
        return 1
    fi
    if [ "$1" = "check" ]; then return 0; fi
    if check_github && do_update; then
        echo -e "  [+] Downloading latest version (v$REMOTE_VERSION)\n\n"
        echo -e "  [✓] Auto SSH-Key successfully updated.\n"
		send_counter update
        sys_log "AMTM Update: (v$REMOTE_VERSION) successfully installed."
		return 0
    fi
    return 1

}

send_counter() {
    local event_type="${1:-update}" url="" base_url
    base_url="https://script.google.com/macros/s/AKfycbzg5z1ihLgkxqsvDWoPwYhltX_1YSl8uWsnlcbG-444jJDIesssrC61PMWn6siCunMt/exec"
    case "$event_type" in
        update)  url="${base_url}?event=aukey-update&version=${SCRIPT_VERSION}" ;;
        install) url="${base_url}?event=aukey-install&version=${SCRIPT_VERSION}" ;;
        uninst)  url="${base_url}?event=aukey-uninst&version=${SCRIPT_VERSION}" ;;
        *)       return 1 ;;
    esac
    [ -n "$SCRIPT_VERSION" ] && curl -fsSL --max-time 10 "$url" >/dev/null 2>&1 &
}

set_github_branch() {
    while true; do
        get_github_source
        show_header
        printb "╔═════════════════════════════════════════════════════════╗"
        printm "                      Set Github Branch"
        printb "╠═════════════════════════════════════════════════════════╣"
        printr "  Branch: [$BN]"                                "$CURRENT  "
        printb "╠═════════════════════════════════════════════════════════╣"
        printm ""
        printm "  $N1 main (JB1366)"
        printm "  $N2 Development (JB1366)"
        printm ""
        printb "╚═════════════════════════════════════════════════════════╝"
        printf "%b" "$menu_buffer"
        while true; do
            printf "\n$NC Selection [${BL}E$NC=Exit]: "
            read -r choice
            case "$choice" in
                1) NEW_BRANCH="0" ;;
                2) NEW_BRANCH="1" ;;
                e|E) break 2 ;;
                *) freeze 2; continue ;;
            esac
            break
        done

        PREV_BRANCH="${BRANCH:-0}"
        BRANCH="$NEW_BRANCH"

        if grep -q "^BRANCH=" "$CONFIG"; then
            sed -i "s/^BRANCH=.*/BRANCH=\"$BRANCH\"/" "$CONFIG"
        else
            echo "BRANCH=\"$BRANCH\"" >> "$CONFIG"
        fi
        check_github
        printf "$NC\nPress $B_COLOR[Enter]$NC to switch to [$BN] branch & restart script..."
        read -r restart
        if do_update; then
            exec "$REPORT_SCRIPT" install "$@"
        else
            echo -e "\n$RD[!]Error: Branch update failed! Reverting to previous branch...$NC" >&2
            BRANCH="$PREV_BRANCH"
            if grep -q "^BRANCH=" "$CONFIG"; then
                sed -i "s/^BRANCH=.*/BRANCH=\"$BRANCH\"/" "$CONFIG"
            else
                echo "BRANCH=\"$BRANCH\"" >> "$CONFIG"
            fi
            get_github_source
            pause
        fi
    done
}

node_auth() {
	if [ ! -s "$SSH_KEY" ]; then
        echo -e "\n$YL[!] RSA Keys not found.$NC"
        pause
        return
    fi

    echo -e "\n$GR[✓] RSA Key found at: $WH$SSH_KEY$NC\n"
    echo -e "$BL═══════════════════════════════════════════════════════════"
    echo -e "$NC              Verifying Node Authentication                "
    echo -e "$BL═══════════════════════════════════════════════════════════\n"

    AIMESH_NODES=$(nvram get asus_device_list |
    sed 's/</\n/g' |
    grep '>2$' |
    awk -F '>' '{print $2 "|" $3}' |
    sort -t . -k 4,4n)

    if [ -z "$AIMESH_NODES" ]; then
        echo -e "$RD[!] No AiMesh Nodes detected in NVRAM.$NC"
        TOTAL_NODES=0; any_success=0
    else
        TOTAL_NODES=$(echo "$AIMESH_NODES" | grep -o "|" | wc -l)
		any_success=0; VALID_NODES=""; new_nodes=0
        for line in $AIMESH_NODES; do
			ROUTER="${line%%|*}"
            IP="${line#*|}"
            case "$IP" in ""|"$ROUTER") continue ;; esac
			if [ -z "$ROUTER" ]; then ROUTER="Node_$IP"; fi

            printf "$NC[*] Testing $GR%-14s$NC (%s) " "$ROUTER" "$IP"

            SSH_ERR=$(/usr/bin/ssh -p "$SSH_PORT" -i "$SSH_KEY" -o StrictHostKeyChecking=no -o BatchMode=yes "${NODE_USER}@${IP}" "exit" 2>&1 >/dev/null)
			SSH_RC=$?

            if [ "$SSH_RC" -eq 0 ]; then
				echo -e "$GR[✓] AUTHENTICATED$NC"
				any_success=$((any_success + 1))
				VALID_NODES="$VALID_NODES $ROUTER|$IP"
				if ! grep -q "$IP" /jffs/.ssh/known_hosts 2>/dev/null; then
					echo -ne "    Capturing fingerprint & updating known_hosts "
					dbclient -y -p "$SSH_PORT" "$IP" "exit" > /dev/null 2>&1
					if grep -q "$IP" /root/.ssh/known_hosts 2>/dev/null; then
						grep "$IP" /root/.ssh/known_hosts >> /jffs/.ssh/known_hosts
						sort -u /jffs/.ssh/known_hosts -o /jffs/.ssh/known_hosts
						echo -e "$GR[✓] DONE$NC"
						new_nodes=$((new_nodes + 1))
						TARGET_KEY=$(awk -v ip="$IP" '$1 ~ ip {print $2, $3}' /jffs/.ssh/known_hosts 2>/dev/null)
						if [ -n "$TARGET_KEY" ]; then
                            echo -e "    Node Host Key: $BL$TARGET_KEY$NC"
                        fi
					else
                        echo -e "$RD[✗] FAILED$NC"
                    fi
				fi
			else
				if echo "$SSH_ERR" | grep -q "No auth methods"; then
                    echo -e "$RD[✗] Failed: Invalid Username or SSH Key.$NC"
				elif
                    echo "$SSH_ERR" | grep -q "Connection refused"; then
                        echo -e "$RD[✗] Failed: SSH Connection refused.$NC"
				else
                    echo -e "$RD[✗] Failed: Unknown connection issue.$NC"
                fi
			fi
		done
    fi

    sed -i '/SSH_NODES=/d' "$CONFIG"
    if [ -z "$VALID_NODES" ]; then
        echo 'SSH_NODES=" "' >> "$CONFIG"
    else
        echo "SSH_NODES=\"$VALID_NODES\"" >> "$CONFIG"
    fi
    if [ "$any_success" -gt 0 ] && [ "$any_success" -eq "$TOTAL_NODES" ]; then
        echo -e "\n$GR[✓] All nodes ($any_success/$TOTAL_NODES) authenticated successfully!$NC"
        if [ "$new_nodes" -gt 0 ]; then
            [ "$new_nodes" -eq 1 ] && suffix="" || suffix="s"
            echo -e "\n$YL[!] $new_nodes new node$suffix successfully authenticated.$NC"
        fi
        pause; return
    else
        if [ "$any_success" -gt 0 ]; then
            echo -e "\n$YL[!] Partial Success: Only $any_success of $TOTAL_NODES nodes authenticated.$NC\n"
            ACTION_MSG="Continue with current nodes only"
            KEY_LBL="$LC"
        else
            echo -e "\n$RD[!] CRITICAL: SSH authentication failed on all nodes.$NC\n"
            ACTION_MSG="No Nodes Detected"
            KEY_LBL="$LR"
        fi
        echo -e " Choices:\n"
        echo -e "  $BL(Enter)$NC Retry authentication"
        echo -e "  $BL$KEY_LBL$NC     $ACTION_MSG"
        echo -e "  $LE     Exit to main menu\n"
        printf "\n$NC Selection: "; read -r choice
        case "$choice" in
            [rR]|[cC])
                echo -e "\n$YL[!] $ACTION_MSG...$NC\n"
                if [ "$any_success" -eq 0 ]; then
                    sed -i '/SSH_NODES=/d' "$CONFIG"
                    echo 'SSH_NODES=" "' >> "$CONFIG"
                fi
                echo -e "$GR[✓] Environment configuration locked in.$NC"
                pause
                return
                ;;
            e|E)
                return ;;
            *)
                printf "\n$BL[i] Retrying authentication...$NC"; sleep 5
                echo -e ""
                node_auth
                return
                ;;
        esac
    fi
}

ssh_keys() {
	if [ -f "$SSH_KEY" ]; then
        echo -e "\n$YL[!] RSA Keys already exists.$NC"
        pause
        return 0
    fi

	if [ -f "/jffs/.ssh/id_dropbear" ] && [ ! -f "/root/.ssh/id_dropbear" ]; then
		while true; do
            printf "$BL\n[i]$NC Stored RSA key detected in $BL/jffs/.ssh/$NC Proceed? (y/n): "; read -r update
            case "$update" in y|Y) break ;; n|N) return ;; *) freeze 2 ;; esac
        done

        echo -e "\n$GR[!] Linking and configuring...$NC\n"
        echo -e "\n$GR[+] Public key to enter in WebUI:$NC\n"
        if [ -f "/jffs/.ssh/id_dropbear" ]; then
            dropbearkey -y -f "/jffs/.ssh/id_dropbear" | grep "^ssh-rsa"
        elif [ -f "/jffs/.ssh/id_dropbear.pub" ]; then
            cat "/jffs/.ssh/id_dropbear.pub"
        elif [ -f "$SSH_KEY" ]; then
            dropbearkey -y -f "$SSH_KEY" | grep "^ssh-rsa"
        fi
	fi

    if [ ! -f "/jffs/.ssh/id_dropbear" ]; then
        while true; do
            printf "$NC\nDo you want to create RSA Keys (y/n): "; read -r update
            case "$update" in y|Y) break ;; n|N) return ;; *) freeze 2 ;; esac
        done
        echo -e "\n$YL[i] Creating RSA Key in /jffs/.ssh/$NC\n"
        mkdir -p /jffs/.ssh
        dropbearkey -t rsa -f /jffs/.ssh/id_dropbear
    fi

	rm -f /jffs/.ssh/known_hosts /root/.ssh/known_hosts >/dev/null 2>&1
    mkdir -p /root/.ssh
    cp /jffs/.ssh/id_dropbear /root/.ssh/id_dropbear
    echo -e "\n$BL[i] Copying /jffs/.ssh/id_dropbear to /root/.ssh/id_dropbear$NC\n"
	SSH_KEY="/root/.ssh/id_dropbear"

    if [ ! -f "$SS_FILE" ]; then echo "#!/bin/sh" > "$SS_FILE" && chmod 755 "$SS_FILE"; fi
    if ! grep -q "## sshpairs" "$SS_FILE"; then
        echo -e "\n$GR[+] Adding RSA Key to services-start for persistence on reboots...$NC\n"
        echo "cp /jffs/.ssh/id_dropbear /tmp/home/root/.ssh/id_dropbear ## sshpairs persistence" >> "$SS_FILE"
    fi
    if ! grep -q "## known_hosts" "$SS_FILE"; then
        echo -e "\n$GR[+] Adding known_hosts to services-start for persistence on reboots...$NC\n"
        echo "cp /jffs/.ssh/known_hosts /tmp/home/root/.ssh/known_hosts ## known_hosts persistence" >> "$SS_FILE"
    fi

	echo -e "$B_COLOR═══════════════════════════════════════════════════════════════$NC"
    echo -e "                     ACTION REQUIRED NOW"
    echo -e "$B_COLOR═══════════════════════════════════════════════════════════════$NC"
    echo -e ""
    echo -e "[*] STEP 1: To complete Key Generation, paste the displayed public key"
    echo -e "[*]         into WebUI > Administration > System > Authorized Keys"
    echo -e "[*] STEP 2: Click 'Apply' in the WebUI"
    echo -e "$YL"
    echo -e "[*] After clicking 'Apply' in WebUI, SSH session will end,"
    echo -e "    and you will still need to finish Step 3.$NC"
    echo -e ""
    echo -e "[*] STEP 3: Go to Asus WebGUI > AiMesh > System Settings > Press System Reboot"
    echo -e "$YL"
    echo -e "[*] After system reboot, reconnect via SSH/PuTTY, run:"
    echo -e "    /jffs/addons/AutoSSHKey/autosshkey.sh"
    echo -e "    then select node auth option #7 to authenticate the nodes.$NC\n\n"
    return 0
}

del_ssh_keys() {
    if [ -f "$SSH_KEY" ]; then
		echo -e "\n$YL[!] RSA Keys exist.$NC\n"
        KEY_NO=false
        while true; do
            if [ "$uninstall_script" = "1" ]; then
                printf "Uninstalling Auto SSH-Key, Do you want to delete RSA Keys? (y/n): "; read -r delete
            else
                printf "Do you want to delete Keys? (y/n): "; read -r delete
            fi
            case "$delete" in
                y|Y)
                    break ;;
                n|N)
                    if [ "$uninstall_script" = "1" ]; then
                        KEY_NO=true
                    fi
                    return 0 ;;
                *)
                    freeze ;;
            esac
        done
	else
		echo -e "\n$YL[!] No active RSA keys found to delete.$NC"
		if [ "$uninstall_script" = "1" ]; then
            return 0
        fi
        pause
        return 0
	fi

    echo -e "\n$GR[+] Public key to remove from WebUI:$NC\n"
	if [ -f "/jffs/.ssh/id_dropbear" ]; then
		dropbearkey -y -f "/jffs/.ssh/id_dropbear" | grep "^ssh-rsa"
	elif [ -f "/jffs/.ssh/id_dropbear.pub" ]; then
		cat "/jffs/.ssh/id_dropbear.pub"
	elif [ -f "$SSH_KEY" ]; then
		dropbearkey -y -f "$SSH_KEY" | grep "^ssh-rsa"
	fi

    echo -e "\n$YL[i] Purging RSA key footprint from environment...$NC"
	rm -f /jffs/.ssh/id_dropbear /jffs/.ssh/id_dropbear.pub /root/.ssh/id_dropbear >/dev/null 2>&1
	if [ -f "$SS_FILE" ]; then sed -i '/# sshpairs/d' "$SS_FILE"; fi
	echo -e "\n$GR[✓] RSA Keys removed successfully.$NC\n"
	ssh_init

    echo -e "[*] To complete removal, delete the public key displayed above"
    echo -e "[*] from WebUI > Administration > System > Authorized Keys"
    echo -e "[*] Click 'Apply' in the WebUI, then the SSH session will end.$NC\n\n"

    if [ "$uninstall_script" = "1" ]; then
        return 0
    else
       exit 0
    fi
}

do_uninstall() {
    echo -e "\n$RD[!] WARNING: Removing Auto SSH-Key...$NC\n"
    while true; do
        printf "Are you sure? (y/n): "; read -r confirm
        case "$confirm" in y|Y) break ;; n|N) return ;; *) freeze ;; esac
    done

	if [ -f "$CONFIG" ]; then . "$CONFIG"; fi
    rm -rf "$INSTALL_DIR" 2>/dev/null
    sed -i "\|$REPORT_SCRIPT|d" "$PROFILE_ADD" 2>/dev/null
    sed -i "\|## sshpairs|d" "$SS_FILE" 2>/dev/null
    sed -i "\|## known_hosts|d" "$SS_FILE" 2>/dev/null

    uninstall_script="1"
    del_ssh_keys || return 1
    if [ "$KEY_NO" = true ]; then
        echo -e "\n$YL[!] RSS Keys and Fingerprints preserved in /jffs/.ssh$NC"
    fi

    echo -e "\n$GR[+] Success: Auto SSH-Key uninstalled.$NC\n\n"
    send_counter uninst
	sys_log "(v$SCRIPT_VERSION) successfully uninstalled."
	exit 0
}

sys_log() { logger -p user.info -t "Auto_SSH_Key" "$1"; }

pause() { printf "\nPress $BL[Enter]$NC to return..."; read -r discard; }

freeze() { printf "\033[%dA\033[J" "${1:-1}"; }

hasta() {
echo -e "\n\n\n$BL" #════════════════════════════════════════════════════════════════════════════════════════════════════════════#
echo -e "                                                                                                                        "
echo -e "                                                                                                                        "
echo -e "             ██╗  ██╗ █████╗ ███████╗████████╗ █████╗      ██╗      █████╗      ██╗   ██╗██╗███████╗████████╗ █████╗    "
echo -e "    ██╗      ██║  ██║██╔══██╗██╔════╝╚══██╔══╝██╔══██╗     ██║     ██╔══██╗     ██║   ██║██║██╔════╝╚══██╔══╝██╔══██╗   "
echo -e "             ███████║███████║███████╗   ██║   ███████║     ██║     ███████║     ██║   ██║██║███████╗   ██║   ███████║   "
echo -e "    ██║      ██╔══██║██╔══██║╚════██║   ██║   ██╔══██║     ██║     ██╔══██║     ╚██╗ ██╔╝██║╚════██║   ██║   ██╔══██║   "
echo -e "    ██║      ██║  ██║██║  ██║███████║   ██║   ██║  ██║     ███████╗██║  ██║      ╚████╔╝ ██║███████║   ██║   ██║  ██║   "
echo -e "    ██║      ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝     ╚══════╝╚═╝  ╚═╝       ╚═══╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝   "
echo -e "    ╚═╝                                                                                                                 "
echo -e "                                                                                                                        "
echo -e "$NC\n\n\n" #════════════════════════════════════════════════════════════════════════════════════════════════════════════#
}

rm -f /jffs/addons/AutoSSHKey/*.sig* 2>/dev/null
case "$1" in
    amtmupdate)
		shift
        ScriptUpdateFromAMTM "$@"
        exit "$?"
        ;;
	*)
        get_main_fw
        menu_vars
        check_github
        ssh_init
        do_sig_verify_header
        install_menu
        ;;
esac
#Signature: sigmon/1 project=AutoSSHKey file=autosshkey.sh version=1.2.8 sig=ecdsa-p521-sha512 key=sha256:684b7b8e1c0b01784cc323603e4ee0e7422b83d77f8ba48d0333723a2eaea4ab pq=ML-DSA-87 pqkey=sha256:cd19d37c928f379c31423555b3c9796c69bc952e6841a720f4467515381fa8a4
#Signed: 2026-12-31 12:34:39 UTC (v1.2.8)
#-----BEGIN ML-DSA-87 SIGNATURE-----
#f9t7k74Jf/Omuh/KLukJl5zj6ZIhjQ5i0PI/q6DVTZ3bd6xuNPUd4n6ed2dC8p3V
#mTUvArsjP2D7J0zXPRAcuFaVTrikTxjk0lNdft7UeKCjLgC+h3PjXsGbXyfqCBtw
#lpTABKqxi+Ci2Chc5/Vi/5YWga606zdTDOwIMA6qnUfb8ZxnjGcuxNbks/QqQ9WA
#Hfarbs8SfNEjyv8PjdwHgxW6NBNHMnLYn6fYtSJgK7Z6wwSR+v89GCLOp/Tk4Dfm
#xITJh25kAczbm4PkBnKEtpUjjhZ2Z7E0JXoJPAQVx8T72zSDLCglsmf6hUp20uz+
#06HAFbBEpt87vFlPbwstD0ZOkmHC6/3voM/RR/COCft4A0aqIHoHSrpMSunViHTN
#9BeydX6BWMJMI5gI3Qh8iFJbP5hDGDfT8mqI5c8o9xAfm0emHdIgZaEJidgDJFYY
#APo9Np31iFKP6SHQmy4MV7CZTa4hFd7dLrtm8a8tSM4B03XdQtkEAhNxWQ0KcA7R
#jA+O2aMPCUQy0NsqloZaWXFom7AU7Qu9YYH7tXgU29iH6/vfmtmmYL/ofXmHRX2u
#g9QJsI37RRwJJUdG3egiioBOumMJNrkisWXssh0PE8xr4iwF5VDBp8mKFMBFPLLE
#t1BvGi+B6m0OqnkTe4ALrNh3JrJ8BJtyxfim3ZDV67+5b0Tj5EDVl32+6DOk6DCc
#y6nmXuOu6k3kGOHS+w0BVxe3SFvOpdA7pm2dKPoHPnGlPaevolsgPW8lvSZvhSiD
#dsazp/AKscjClM3ZxLyVpniNaop0VKVWNFZqY3R2Yz7twTaZeV1wpKG1QjUF46UC
#hjigmw2Irv+OjA+szPZVhNo16BpaqImik6mKVNr0omT71gYwZSPg21flt4k9VRB4
#7Y5675QxP/1xUTwy1uYxVOwa2/Xiu8u4C+RkYp6oxVCSlbqyI6N819wORZAy3dEh
#uWUV1r3h5+193Td+C+73c3D3dbXqTp+gbS1X2yhk9vf9eM+1jQYU16/DE6MJGpxY
#62SJ+Gn1N0a2EveOZMfldQtiiAUZiLyo/cfDD+qIIUWI34u/DbMeqdX5xkkODaTt
#aTB/rMge5SpfZrZqKgxDf/iZbsQkqP4eScpvtpn6h94gLNrZoz9XfknXIpkjKLrT
#MFxhgopMnEOagseq7N44xRqRnz3e1KQoqu8bk3F6L6sIWorzCdWkoKwxGVAm6YQo
#6Dq/PdM48sk10BWM7aKx2z8rUXXnPD94DG8o6qPySLsdMc9nxzv/uSXj5QcExfVj
#BwQ2g+u5W9Llto94IsT5+5zhsCcetYnk6CFK7nTe73t6mkhdgVZLHdX4tIzSNekw
#61gGzNcux2pvpDwPUohH09vfOruAPih0PXFFQFbEqcR5u2kQtnFwaGuGGprzL0J1
#dwYEbW+lwQUiUVQdtiDhduIgFdBHsV4flUS1d4GQn0cFbJiT7CtJnYlzaoZPACp+
#9mlhWvxad9wac0UY4ldIxvJXN3j4vUQy98DY8oqd7wVsmIZELLAAn3aMuHVqqiPs
#A4ap2S6SIPWZTtxF9F8rm7NTL/juUsFwByZD3e1VCGlvGW/UF0smWNigmu+8VNTU
#IqFh4pFUynRf9T9GSHKX/851kcVqDC3Z2P+7udnaUImBooukc7PFSmX6lSnG22ct
#bs6lFmNrFQg+6F3Tr2+QxKgzyIXBeVmQoGPwzpls4SEx3YxWUmHfYybAfFXvlSnJ
#3gSdDghekzFGE5OK3NtVRrmjWmrWzVvdzZ9TuVHpTbSeP7NxH7CpGaeCCrJWwv/A
#1DdtbanhC94sfqEOOyVzQKK3ZaXVRq05W8DbRFEadglMjU0pgc6LvXbUDO8zAKTl
#a5JKepusAle0ztjq2tR8ciNq9QVXFXx26A7XiSDBljGEunmEXvZR6D5Kmcx+Ajxs
#U84PIPAFmY9onqCj6gw3S8tMbFnQPJXEIip0MNBnku7laKpya0qBSpV06W7t2+24
#lKQencipUtrmUtmAUlSxGrVze6iUlF1SBowjuNUe3gHL3g3TrxF9d1rpCi5CTZ9y
#kPlNt+hRpwUy7Ut43suYdUFg1FYkeX8DCxGPVyieadUUmVW8AsQs4eZYuI/FxGe0
#G8um5V5l6+UYwftcqFx1+7iCtt18rp2emB+In3rmcmghc5dNYWCYdoLQ0ekaSL6Q
#HMZsCQqlBouKHK3tkKfMxUr3+adBZsGiRXbgl/GURkPS1WDzkzwN7MIrbRpz4fnu
#oDDcBTxN72IY6d7rJuR47+ZZwaGzhZQh1QKFsCypTT/Ewcs0Xc6w/jfoYBn/xEW3
#9G4AI477zgbP3CfcyQ+t1qbz4H1F0ZmmYQlC3UXg8bkdgcN42rItDIJgkmh0pAvU
#77rwFgZxKi6+1Yz7FD2+ea5RJHZNzxbuRXc4HLk/3xYOJo33cnsL08Cv7V9MWAnk
#Cl3FJ8TGkt0o6zaJTREjYdpHJHPJygKPKR1mWg2rt5oG3/r7Rlhz1eNv0tiuI8mE
#MYN+qezdGjXY1NYnkci7VjGwsnfJqz14RSNn5S33U/kl9+1doHfacB6fpHWNiyB+
#jkU4AWaurmEg+e5Yqk2Npu2n17OCyj1jtZhLQwrCTKJJ4C08T42OMkpZY2N0W8X/
#Bk0w13UReU2Y0DP2luE/KG/CN+8wmGLddd4336L+CniVMg3OqxQ+YFt+wzs/nmS9
#zfnC34GRab3xBCb7+7z5JqDYtlq6H36QKGrt0+EbBVdekxOs08Umb7m7WJqgrASP
#/ZJJ8LlYtDPCai3VA5wEADw/j24Kzc/5ahj3KXRJJ+SoUSD0BgH4sgF/JAW/P9rz
#TOQWCQFGK96wtnkDyeICaTkBRdaLD91r3iznWjr4xmLvZaLJxCx79ujBJHZpG6Pp
#cs2ExFbJzxlkaRzJCo1LEXKL2sIreKh+UJGemFCXoNq41gcz9EBEwZGw3S7tAwju
#BDjjg9vS4UjfpWuw6vblVZo4d2guX0xFrgs1lQwwm2qo2Ye3Kj9nS6VJ1hXrer1I
#W/7CeMjiDmbXmCkRbR59E2qY0gNskq/OjqibCLHqX6yvTTjTIRh6Cv/NufYplMvD
#/S2MeBfyfmxkcES5zvscd5uhX0nc1OK9zkOrmt3uDDhES+fSKlzKcF037DqkgGCd
#XUTy55uBV2uDbDJIkC81iuZhg+Y0RDpA9BS7ctrnUnfwNLA42tWdaD9u3obZXf//
#YQ/USdcWya3+z02KEC43JQYWdc5PdmEUBW+EcuxQ/0E4CtL6cofa71E0ODsSmCcI
#L1Wciz78OkTU3diVv9BOgdVMPjUjT1VEo8KTgEWOGp6/zcMygL3MReRsRZXATAP8
#VpX6+hDFtSmQ3/Ekw1mQl8K067Mm3SlzlNJ1yA4C6jVOaV5xIzukPybN02Zywgtx
#IZnL1p22J0N84M9poCuOFcnFdt4HL8YPDU6/XbtuDmJbsr9WLUyxr1uW4x5oDoT8
#OndXo/eKHePmnwTIaXrJY6xpD7k2FcG5D7+TjwCU7raTSMe9q1r3OTO1k95sQvmQ
#W5HcPNLQ2Yp1zfTpFIQj4vzKck3LWCLU4Nj6Ihj2q4RC9YaiXvLutzJ5OtdGwSKr
#i6JOzsGWbkWvlshpQP59TlyGTbiqLU4FhdnP0vIumqPF/tIDJgwmNhfI/grWewp+
#YoIHHF6r+y1CYZzTH+4uzXXme6OQO807h0uZ6vzujO3YqQ3TObcIEEcyLSscl35s
#1U9onPJlFqEW7sbu9bZO+KKUnlUoXrjEeIYau/I4l9qbScByJyknnPQgQkBfanGB
#q6CbS/oSDioqI/f1El/2jiZGGmh5T4J8SDZgVXI8qlxvTonMsDci1bU0vV6xjSI6
#H6ECSdEf+UQs1Z5tH1pk2xiOd5jY2ZCNaAIDUUSYDg9QebiFQNAbTfuTzZbSjC0v
#A7kP0Y90FvtZcLgTfKip2PFdQphoU2j2/Dy8zxSDRkLxt+xIQUY3XonNj7Bo254H
#BD7HZLHoKtuYxFtdxG1Jyf7HAa4Or9Y63jDjMR91ZCLBgqT9bSasdPTpbquz5szt
#3+JDOmKHIHOzOTkscTw8pgHjtpB6BzQUvOzLhVBhBZo/Tlx9gOV0KAcBk82eJYzy
#i0vPiPMZ3D3miZZj5CtCIAJyCpVxaL5++ZrVe2fwpMF0I2ruTnnqADqgrnQl6Ql+
#eMQNPcfsnYmUA5QulL1Z5G1ldQwKkP7nnDgfmSvJzlnlSOt2IZrcL/xxJQXoKFED
#0t3Ab4TnCK5ew9oLnpKHWGrWzXWVNYJ75/wwDnnZZSx8VU+CvF9WktO5vMvSD14c
#+JY8/kOVrI1VZjXiLpUUVGnUJ7z003Mt0CABqQsxcc16i1GA1UiXHuE30ZbS6Nv9
#WqDTRlkHS/W32pvKgfH6fQQqPERT5iOOnF1SqoVfrpOvxTxdT6HlZWhgLaioj+0+
#tWSWofubzyfW7ipOm4uVfKMq437Di5HOtQGQ+HE3UkcDz1u6KrMzOBA6r6N5ruoS
#6Zae1hD6zukdURm09RNBazEOg9QcvYFM+HAdqGn6V74bFIqU4ndLj7QoRuh3j3Wo
#P6RJRjKdjfAfBe8O0r7JHYgCkLec5YDZCzyEWQcaoWc5Jz8lc5BM7GKkL5y1FtEt
#kF4XVALf4PjypA9ZduugziHspL+TRa4FFNjCQpXqQJSyVEVceuIsLL2q1FUwNoeo
#QlfwRaKyjj+ggifK40LvxAFgUZ66727YEe9PpgXOiQ//3BIZp2GoSsAWbAZiueHx
#Nj4kWOBhHIAysJj3c3QYLbs7QsELNFd0w6eG4eJGjhQZFNKU6DtZ9FSMbDhWOj6e
#PoxmGozPQRWUTtVVEfieeiEITBPkiLRifh98/UKoElMrdAMjxAs9Z/SdjZvQaDqI
#T5nm37JfuPEfTacVhmuzd062aznFYam+H80pIg2KWvcfhm2rhh4WXYDlk0AWPFyh
#L48QDBEg6QmAIREuuagCJnUU/2qDb0E0zRwCM0VCfljvWf6JWyCnOb4fW74+nA/I
#Q2jvCRqxn3V4q/1xYe/ePH6hZ1gp+zQRs06umwzFEBvqFHYVCIMw6NHe/fUZF615
#snJoextBNxrjw1oz/K9d/A6FebAjq44mBFe1aUW/xnXp5w9JjTRTQryQ6FxHiwC+
#rNl3yHBROTpoXWanTsfaBW7uptmMOXJ4p5P9mw4rWwjx9fP4iUQzPNH1XtbTBTjf
#JTDLAOqR/2OSTtiFkwLlZvaoj1oB41xAF5VdkcYhapGUFO++WGLcAWXw0nQlN9i2
#CMCMiprthp7uLjF90N1X2df1EdiIzxtGavsPqisNyFvh5ryv/8deuNUeao2erdJN
#Sgt29VuTkQqnarROJjwtafcaE9+33djdVzx0yfbB8t2ccCch+ab9yUWP/mQMqZmb
#I7sCWFWuAPTGKpcQDnO9drasa9otgCyfK9ruthS9tYiksK+1oq0iaddfjVuSyLPd
#ebO2Ac0aALmoptYHEEfB0xR5z0F51IeUKSqokD+J1445YVT4uFP0Prh2UdbY7H9J
#9QiXsh+P7OSd/7HrHzuzV3wtiRXoAR/rmZ24JZTSZFV/zGilc2wIzpqCpSc7jBb8
#LWN8+yQ2wnLRUZBGmzb8G+uDUHPfvvgcHzmx9Fhmv0RpN8lwxNWMf+6BuIALbUeq
#paJ/3rr/IgDiv0+mMAlpZ2jPhFCRd5G3EiUy9y0pe0XrUlyokRViGqgtcyvfZ19p
#tNAtKJYvPP6FrkdB/DWtlDWZ/xXHWqq/f8ACax8U4HfHbqMyqXsgXTSnMTmZyItV
#hBug0l7JgTtGdVlGJYvFUIAjO4Ef0mvYr9jdi/DIwVbhr6Dgqb8CZCGarOFVtlnP
#KORz7/UUcK5VWd6WQGxgQ6jKN0S36VegmZzaiQvhMaur+pqnRj82/hHZo+g54Rjz
#0/fTMn4S2a8Y3/PY6uV66+ES1iuAgDxhwpy3Y8jVgFy6TK418ijIjUxyZVEFC+Gz
#UVqm9oot0VNthfZ6QxP5gEB+gxCdn4lgx9wHgYMCxceSFOyD3B7T40O5crRI0XMF
#E4l1d4/MFhMmgh431pcm2VMDE3ANH/bNGMV972qIBuBHYnqusbTc/zA4QNHgBAdH
#SX1+kKbMRFySKDJES5mbw/whMTbM6e/9Aj1SYnIMRGR1dnmrw9X7AAAAAAAAAAAA
#AAAAAAAAAAAAAAAIDRYZISgtNw==
#-----END ML-DSA-87 SIGNATURE-----
#-----BEGIN SIGNATURE-----
#MIGIAkIB1QfvLvI1csgMR9g5d9Yxu3bTntIW7YrswZ/HmeqcxHY1DAW05vUf8GI+
#aIL9sUzb7SC93bdDgQHcA/9QHdZOjjYCQgHl9qRNn2H0N73DPHO/tZGyk3t+l0sI
#Z0dQprZPAWv/nd0TTMcHhj0S/5cgFrWQ7lOT1M1v7RS+DaxmM3f8DNphLw==
#-----END SIGNATURE-----
