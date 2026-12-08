#!/bin/bash

usage() {
    >&2 echo -e "VLESS-XHTTP-REALITY server builder"
    >&2 echo -e "Usage: server-lxr <w=webpath>,<d=dest.com>,<prv=yy>,[pub=xx],[shortId=zz],<p=listen-port>,<u=id0>,<u=id1>...,[proxy_acpt]"
    >&2 echo -e "Fallback format: fallback=[host]<:port>[:/path] Like: 'baidu.com:443:/path', ':1443:/path', ':1443'"
    >&2 echo -e "User format: user|u=<uid>[:level:email]"
}

IFS=',' read -ra options <<< "$1"
for option in "${options[@]}"
do
    IFS='=' read -ra kv <<< "$option"
    case "${kv[0]}" in
        d|dest)
            dest="${kv[1]}"
            ;;
        p|port)
            port="${kv[1]}"
            ;;
        proxy_acpt)
            acceptProxyProtocol=true
            ;;
        svnm|serverName)
            serverNames+=("${kv[1]}")
            ;;
        sid|shortId)
            shortIds+=("${kv[1]}")
            ;;
        prv|privateKey)
            prvkey="${kv[1]}"
            ;;
        pub|publicKey)
            pubkey="${kv[1]}"
            ;;
        u|user)
            xuser+=("${kv[1]}")
            ;;
    esac
done
unset IFS

if [ -z "${dest}" ]; then
    >&2 echo -e "Error: Fake Destination undefined.\n"
    usage; exit 1
fi

if [ -z "${port}" ]; then
    >&2 echo -e "Error: Port undefined.\n"
    usage; exit 1 ;
fi

if [ -z "${prvkey}" ]; then
    >&2 echo -e "Warning: PrivateKey undefined, Generated new...\n"
    read -ra kv <<< "$(/usr/local/bin/xray x25519|cut -d ' ' -f3|tr '\r\n' ' ')"
    prvkey="${kv[0]}"
    pubkey="${kv[1]}"
    >&2 echo -e "PublicKey: $pubkey\n"
fi

if [ -z "${webpath}" ]; then
    >&2 echo -e "Error: webpath undefined.\n"
    usage; exit 1
fi

if [ "${#xuser[@]}" -eq 0 ]; then
    >&2 echo -e "Error: User undefined.\n"
    usage; exit 1
fi

if ! [ "${port}" -eq "${port}" ] 2>/dev/null; then >&2 echo -e "Error: Port number must be numeric.\n"; exit 1; fi

# inbound frame
inbound=$(jq -nc --arg port "${port}" '{"port":($port|tonumber),"protocol":"vless","settings":{"decryption":"none"}}')

# User settings
for user in "${xuser[@]}"
do
    IFS=':'; uopt=("${user}"); uopt=("${uopt[@]}")
    uid="${uopt[0]}"; level="${uopt[1]}"; email="${uopt[2]}"
    unset IFS
    if [ -z "${uid}" ]; then >&2 echo -e "Incorrect user format: $user\n"; usage; exit 1; fi
    if [ -z "${level}" ]; then level=0; fi
    if [ -z "${email}" ]; then email="${uid}@lxr.$dest"; fi
    inbound=$(echo $inbound| jq -c --arg uid "${uid}" --arg flow "${flow}" --arg level "${level}" --arg email "${email}" \
    '.settings.clients += [{"id":$uid,"level":($level|tonumber),"email":$email,"flow":$flow}]')
done

# StreamSettings
if [ -n "${acceptProxyProtocol}" ]; then
    inbound=$(echo $inbound| jq -c '.streamSettings.sockopt += {"acceptProxyProtocol":true}')
fi

# Network settings
inbound=$(echo $inbound| jq -c '.streamSettings += {"network":"xhttp","xhttpSettings":{"path":$webpath}}')

# Security settings
inbound=$(echo $inbound| jq -c '.streamSettings += {"security":"reality"}')

# Reality settings
inbound=$(echo $inbound| jq -c --arg dest "${dest}" --arg pubkey "${pubkey}" --arg prvkey "${prvkey}" \
'.streamSettings.realitySettings += {"show":true,"dest":"\($dest):443","serverNames":[$dest],"privateKey":$prvkey,"publicKey":$pubkey}')

# serverNames settings
if [ "${#serverNames[@]}" -gt 0 ]; then
    JserverNames=$(printf '%s\n' "${serverNames[@]}"|jq -R|jq -sc)
    inbound=$(echo $inbound| jq -c --argjson JserverNames "${JserverNames}" '.streamSettings.realitySettings.serverNames += $JserverNames')
fi

# shortIds settings
JshortIds=$(printf '%s\n' "${shortIds[@]}"|jq -R|jq -sc)
inbound=$(echo $inbound| jq -c --argjson JshortIds "${JshortIds}" '.streamSettings.realitySettings.shortIds += $JshortIds')

echo "$inbound"
exit 0
