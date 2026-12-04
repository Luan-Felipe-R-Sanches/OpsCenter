# A partir da raiz do OpsCenter: . ./scripts/terraform-env.sh

unset PROXMOX_VE_API_TOKEN PROXMOX_VE_ENDPOINT
if [ ! -f ./AGENTS.md ] || [ ! -x ./.cache/terraform/bin/terraform ]; then
    printf '%s\n' 'Execute a partir da raiz do OpsCenter com o Terraform local instalado.' >&2
    return 1
fi

opscenter_load_terraform_credentials() {
    local api_endpoint api_token trace_enabled
    api_endpoint=
    api_token=
    trace_enabled=no
    case $- in
        *x*) trace_enabled=yes; set +x ;;
    esac

    if [ -f ./secrets/proxmox-api-endpoint ] && [ -r ./secrets/proxmox-api-endpoint ] &&
        [ -f ./secrets/proxmox-api-token ] && [ -r ./secrets/proxmox-api-token ] &&
        { IFS= read -r api_endpoint || [ -n "$api_endpoint" ]; } < ./secrets/proxmox-api-endpoint &&
        { IFS= read -r api_token || [ -n "$api_token" ]; } < ./secrets/proxmox-api-token &&
        printf '%s\n' "$api_endpoint" "$api_token" |
            awk '/[^[:space:]]/ { count++ } END { exit (count != 2) }'
    then
        PROXMOX_VE_ENDPOINT=$api_endpoint
        PROXMOX_VE_API_TOKEN=$api_token
        export PROXMOX_VE_ENDPOINT PROXMOX_VE_API_TOKEN
        if [ "$trace_enabled" = yes ]; then set -x; fi
        return 0
    fi

    if [ "$trace_enabled" = yes ]; then set -x; fi
    printf '%s\n' 'Endpoint e token do Proxmox devem existir em secrets/, ser legíveis e conter valores.' >&2
    return 1
}

if opscenter_load_terraform_credentials; then
    unset -f opscenter_load_terraform_credentials
else
    unset -f opscenter_load_terraform_credentials
    return 1
fi

case ":$PATH:" in
    *":$PWD/.cache/terraform/bin:"*) ;;
    *) PATH="$PWD/.cache/terraform/bin:$PATH" ;;
esac
PROXMOX_VE_INSECURE=false
export PATH PROXMOX_VE_INSECURE
