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
#Signed: 2026-12-30 18:28:08 UTC (v1.2.8)
#-----BEGIN ML-DSA-87 SIGNATURE-----
#YjhofYwlfzJG7aRfbF7LmzzzkISJ2KlsI0CPmE0J7eRRgCdkdfUtArue+7lAtSqw
#W4VAtntQ/261UlIS0Bp0vvKLzYp1bIbawjzqNW2U9JdYXKBqcVmaUr79RXFrEtcN
#Oz26xPzI8+FKO36Q2qvR2FtyL5CMyL/HlPdxDb/LQEUzZjHiDhopKPrn2Ms/ar0U
#oh4+qQvorHB+3TVcRMY7YekhjroMRrox40N+xKitmkDYAV5KLfeDTLepeO71PQqU
#XL+NM8kCqIQnWcROz0A7gm4/GYC2T2txugXNCXMBsBGKEEWciT/XprxrYfk8UmTz
#EfEMEcvGdD5HcYF2YNgvgrIRKQJeT6SwQH2ANZkPWWOM2pIbGcKsXL+dzZLUg3sO
#LIVbMWMrOmO6MiDXcwj4QrTvE1Dypgxhn51NR7y4rL/RlHp5Hv+N6Ef46bOY1dC+
#VyJz8VdAG+QJlcsFv5TqUSWuZOSBgpUUoSPfKaoq3gRHC+xgxD8nRCxpSYYc/E+x
#gieZmdhVUcgi2C65/MdxzCKqZERD17/em1l0Th90Q+9kHOvedBODup2g7eLeG+4c
#7e6XoAEnF1xw+5V1mtXSYtqzzMh/6Gex7A2ule2fGUnk02JBxZAM+JSRxVh/GhOZ
#8h4qZw2gC3h2TmxLq+S7/B/Zkh/xxCFHSq+fMzSK/Uxu0jAhZqyoeoQWeyhyPWpW
#PIt/P/knUI15tThkdhvOEYIhc/vlrxyh7vfbZkY2M3NdSpnJf07lt/JnvFGMiMTw
#t1p0XLoAakj16+ZDVd5+HUdNiozW6SPIMokQ2AUgyjr5Z0N+M67b5PwwYhorGHqs
#jIJAQ9oIjIMIy27GPh4hYt5xkpa+PLPfDc9WkgTUTRrzTUA1QFvqPHl51fsdZWx7
#+6eZkOX2Qx9+ZFedRygF2gJejTmeyN7jlN1cfRRGIE82dWTuv7M5lPba9juMth7l
#Vo7/eVujjR3ItF3+OgK5HHJ5pzcP0m+LBfF3/sIGHrEcTzyl84wYkkgwkWUkklNW
#GlRLZn+SZZkYFotKEzKCifH9xsWfDMtk1jv5qOj+95763V6XdU8GK60lfFCsUOAv
#xKlNby20HOb5g3vpkQAeDI9zHT2dVnOB4R1TEDrQYytJbrE9vJE9fZYt5eRq7r6A
#bN8TN/ayBHRnD+u7dEjq6GNexjkNXOnyzagF0RU4RTCKveRrvKTWLGxCr93oScXB
#3tueL8btRdHloVhqXfpr7txcwsy1SjBbnDA0H/Y4SnxW+Ug5G8BNkGUEyG/YGHvX
#8o7daLzTQPAYoinMGHNdijyF3PZMvEiviho1afOn7O6pt+3dHbxDAJx7NZpZwVSF
#X2Mz7ykkOxBpdjEnZwRFlbIPT6uHjHHgCBTAAgfPrW8lAEl7hVXdrhY5AngRTA5L
#oYzIZ62feA8fY7nWbPlOtHKQecxlwwg1fA4RHNNlpgxC9nR3AuszURo8fVbNVqFT
#YAPus0Ae0gHcvcpxvvg90yaWkXI4ctp/Kxa3saso37ZjALXexu81CKzpGLt6ESF5
#lO17b2N8xctOLV0Lxmpx5ILhfZqT+YaWNGnCNEJ0DiaAqosiaHGwyAm25IJazew/
#zgyZvF7ilw5T9snCPgEyvDiZ+/EMeEgzyMEonAcQ3rMqr+IgAyfd8iCqnY56/TMT
#6GrMEHN8Q/4zn6GlrT/tU7YNMyltoPAyGsrrjSDDiiZ7vwSwjLd5Y+MDjt2gEFti
#GLBUz13jxa5m8GboG0lAE27DqUfUcNhCzbEvSwcLp0EZyWQDYXHr1AAI3rOwZ0qf
#xz2+dSoEl3lAhjWzxsiNhmtZHN31CIoGKHOYv/I2GafrlcnymuUeI5Q6PuGLiwIo
#15g5hgH6dsQnH87LOCMbRSPXFGojuDcqnj+5p99MVd0B7ApkxIk7gIEW1Vp33UUT
#KKIk6Zv5UBI+1qdsvYFOehP/NvGEYXFBeeiiMNaIYtqtd3LsIN3Ih+tNF552S1rZ
#Rik5+6oSOYoLorHebJ1lA64izRjbrEwANMgGl6ZsMal2aAl1sS1hPYJiUPi7sEGM
#yH6FRvTaBv81IkpO15qnNQlrTn5IUE6iLIZYYvgDBxbiX6PMt/Y2sKpWgRzjdC3v
#XlSaMes7SfYeapxIZrYlbMcnU4uXIKiP4JRXHt7OzSyWvGjznjeoLmnY8M+ZT9j0
#zyG9tJKhb40602w0BS1tcGRnHmJAtJsREMmWMLs5VYU0k4g8sU3wPyPlEHY6jgSa
#uE1SNLXjUGCSChRXIHFcNXM2Pr/l9S2WBN5ZstFkeVTZVR68tyxuiwa3nXV8uuhU
#rNRyV2HG1pXwVZSjregXIe1z7IJ+kGIkPBQI0PZnCChTkGvAQZLEo73wHScMg9bP
#qd1Elyxd3i4tAUzdalRn1zAozws1rJhBdLXoxzAZ57XhZnzHlWjklYxDpjTpc5b1
#3O9Lysm4N5/TOe0jzTZ3rmuvU+XTY1BeHeUvNkxYtcgM1eTF+ufV6z96gYbADCrz
#xL7nNnmqArCd2Gpxx4tVm6mSSg+snb0SDJpeicVG5+notLRncfdvmaTKOD+gGCxo
#BXti+4mmdsYMYQzTi6ZuYfuDgt9gc5a2zhrvUyRN2jNTjIfaB4mPOT0OfbWeGKqg
#Ne77uuCaFBYnOLi1zvFSB+L4eXDsnPcT6Bb4SAEZ0ygWzhEVzeh1a02jWipCpXb8
#morwYufcR2Jk8n/6Tcyi+OT3mFnwNcCExasNsW26I5d7UDvKJ7aP7mkQg5xdg7Z2
#CqbDzRgTc5W5761aBxXUPsY/nSVNu1JUBx02SFtoow4Y1gU2f8h6gDk1YGMxgQEe
#YJLJQKp7Nxp1ly5BInO/IrB0stIw7nyPs0IuXkj4IQ42Z/jCgnVkjn4cfFs5esH4
#hrq9s9ucsncDZyf3ZcK6lr2AaS/ll8w2azGXNKawgQT1aDxj8K2YTQxHhHe75Orx
#oxFqbRtwxoJyD49ZrDlY9wZb/mi5wqLHP7hH1FyE8PkzCq+mOQCJ/2prCsaUblm5
#1oiAYXtkr6p3rQLZ+mdatYJqnm70SswX5E0TGDbF1n0rqutKUH0tWjuse2FadjjA
#IY2dJIremtvHip8fnkXgKwbzWe6ypA38+BuInDr9I8qNUTMor5UnSfMYaGOUhANV
#tppLrLgo5gPALBiDXeqYV8jfh+/0aGcixO7n8rnUg2LkmgjC5orxjdHX9oPN3Cfm
#K/YYRYCkidq3TeQOEfoetMarlY+e7rvtB44aicFgt/ZCZ/X9SoSuidCesPtDzLp4
#NpJS4Z/DDFzDmvi8QEG1rhfdc7Ep0186Hee8nfkYSIDe5X95n9CI4JGJEuJBotm2
#7qzXpt0/yA2a7qFx+q/e05EM85TmIGS0PHSxBig+hj3QmsyWDq9Fx+g2eiOUa88q
#XXoavnc4xI/RHtK7stXikoqwqwih5tLEw8tn49uvRgYCS5JvHTCRjp1ldgiQGg+4
#/IwnZSI4g6ddOE84Qs8+vYvMqu/iYMp/U+/HoEDtyitrWb4EDMO10Ns4HAIk2Lsc
#j9bLPjUhM12c9VNTw66fXKm2Yg46IlrqiV29Y2vnAm7VrtReE0nURupQyh1CUAQv
#bFoq6P4nKWDtyT6I4qRSFdh8VkiwoJ5nek95L8UrMXmER/jy4Q0M0189Bq2LeYcl
#KDgkP/zJdawM7Eoj61tAwZmy+UzLy/4rwv0P/gszXDKwtq68qcUGYfjcoOjTfHq2
#g63GPHmUjGlTaIVScRbl6SSszZW4Fz4qymSWjTL7Dg5chk3AauzrO8lCTCgvoP6E
#LO98V6QsEutBWzG2DW9d8Zm2IE7+rE28lvz5MDwOQqs3WoGg6UNw9TmBfI/Uqmw+
#ti8VhHqVUlBupRj2x/ih9OJxaXGwTIlcu0cpkMzauxQTaAtzVj9RKRfYfWaUV/Yz
#tkPNvfC29rPEUS2AC4OzFpBeX79UXvrtpN54vaOr1JVI4Nu/CsMI06Kx3r/kPU2t
#wfu+SMq8W/C3g5EpbXanArAX6xfF4m6eNdnfWsrm4+kV5V5Fz/c61AJzWrx1s0s/
#Uniun+kI39So481htdPh6Ix7LScQ91uNodOG1Dwr1l2FaeDQkXFHrGCCfl1cPQ+d
#JS8BsqLdzb4dZr5pHANetvnVtFxIvZhGnV6N7CVnvwaRFwjCfLCVnCBc4OTIEgaJ
#3ewN3PyWYPNTlu6gb0/h9noD/Vgv99gqGee4lvVclkoyLy+SywUL/G0ghQVz5h7I
#eSIq2FAWhW8LP69+UIfHHmy8VycJPxGLPcFzWJA33fRP/XNMolx5FzJ4gmVXBGSf
#ABaY16F1Fe8zOnJcb5tfa2dgL3r8/m2DvGzdqLCBQD82Qw/bqz5nBuyCRCCHT1Qz
#I5uoruuxiDD1+QuYWybQQbeN0Oozr+uj2Qqb/6JTxwFORRwJB/AokvG3uNqtmyEz
#R8U77cjJSe41xi/7GDme8oGV6ZBM8QjuTr/w7vZEenytGHi7ZDUOW2iOxN7VevWp
#9uBKoJKP1xBP68IurkNjyjcw5/Y5s5FUYZlmCBKLncLJEpA8l4Fu0pqdMwe6KroN
#gYzoaG9S/y+4N2H00/yFrQA8yi1Y6Zn5WBGyPMa0E3M6yGeiDz6Wkb5ZLqLe7ZPS
#9FSofVSl19X32IuMdMGzem/Dc/R+y3us8JUilXU4UuBVaWxpcaJEgIOpQjiAqRGX
#CchgnemZkWOeAd/yyQMSfTosaU4KKvZU6GxgHVWmkQgJZJtKnVbGy5dAe1+7QDuU
#FPoFUDkKDKct/1o1WJv36xtQevZuOdqj05glXYfS36jWnbzynLxuLCTEaor6F0dD
#igaUEJIC4eCwI8k4GuyzH8dJp1p7Zgbr9xLLIRDzMAIo1wWUHQpq885t2Yn/OSDu
#3aOsIDJpUCVAAn2RbtYCXHgz15jDP4xUbEFdrK0c/tv9Ye1Kc1CN1H0W/IM4V7UJ
#/Oja+oMA0aC1/w4PH6yI0WAh7c3bF8Z5BibP452VVUr4acuRQNnboweYaKAUk82I
#DU7GyhNZ9AqWCA4XzY0R8A9Xd1ntrqWnVRQvx8AmwN97F+U+Qrn51uyRJLV28V9v
#cUbU3EV6ebH1AJG5g0aw321YOW6F+p+s4Zu++crMWqV4dEPkZxqt+CiniSV13obl
#WHrR8GX1MKQUlwwrd8IhPIG8CYW+YwmlzI6ON5XY3ScIGmvgG3wurlss66zm/E2e
#D4W2cwYzPkPK3qXft7wtHfXg7Y+8CCkzQ3joCTMIw4S7vpiAlrIG+yaTeiBRdcyF
#0e3Jun59tNZZJHLYX1VaurrVxCjt7DqlRrz1nV0Bg5rowbz1O7pPb7hBuPgBaLdo
#sDZoFKswck2oMV30228rfdV7CyydW8G2n5lFG7WCOwnz9gZQEmVfxNmX+E3GIOWt
#ugRZpOxmQ1TS/Cpt8/q7aPH/ng3kLuvUC+sw4tMobMdRU7g8qbLaW/WJi+LGzRim
#/ZeskK3SE/o31+CPH5mAlwm7EY7o7hPrM/JWDDn2RDpjos06BZA5jP058Od/x7Zq
#QCfsZ0K574klGMv5gp5GyjbponyFU1RA501qwzW+b8afWLxQUKSYJLob4k3EACt8
#DJBh3BMQKj2wZhn77BzVb95m0/ZTjPhWJu2F1ITNkex6Yw3OEKV3frz/l24S3aKI
#VGZnWrTxUSp5woYOyqe1j3pC099jM6RR47U019pI39ANJ/4dg7FfoD/MwLpMHyrL
#irlmm0AI9Tcvae2gB4j6Hr+ul+ECc96G07eyAceGtlX3SFnnmzUZDFNVAxM1SNy1
#SM9Q9lJQqv1eukdioFuhSToM8JLlgT50bUDbte3NRnr+nfWQDLs7Dqz58CS/J7y9
#SrPtHzMuQJYzEaWlbFU1zD6qqQ0L6qOaOdTdcXnsweMYIYA87qtj9aV3jTLGkb0l
#U0QBJ41zcUyxHK3r7wYdiLVXxZHNcYOOjVzKz6rfmVlNU7HZ8ono52SftNwv6i2+
#QuGz2Gs+RahEPyVqIid2WFBGabBNqkISoH8jt3akO9QASWiDuY+KHhfWaS19U63t
#TpwY9+U+rOcbHYPx+yMGLLeEdXrx/kwpNAmpHidASyMDMkBYlpi/0u8CBQ46er/S
#9xMgKFVnbnKH/A0RJmpyfoCHux8lMV+Em8UKLzE9SG9+naCzzOBGd4DK1e7v9Gds
#v9/w/AAAAAAAAAAJERojKjY+RA==
#-----END ML-DSA-87 SIGNATURE-----
#-----BEGIN SIGNATURE-----
#MIGHAkE5it5yj4dsO3IREVgbys7yAiu3lzD3xnp6CT0k9qG0+pJen3oz5lgUGibC
#GB6MV3o+/Et79UfWmhOSOBxlErPPkQJCAT4wj1yX8NlkaFowZM9yJJ/Lo4BhRNGL
#v/2NxlLJP+0VeD2vgVrqCt10msEllU9XrxzKtv/xzdsKZuJ2oPnRTWxb
#-----END SIGNATURE-----
