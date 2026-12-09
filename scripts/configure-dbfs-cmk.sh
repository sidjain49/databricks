
#!/usr/bin/env bash

set -euo pipefail

RESOURCE_GROUP="${1:?Resource group required}"
WORKSPACE_NAME="${2:?Workspace name required}"
KEY_URI="${3:?Versioned key URI required}"

KEY_VAULT_URI="${KEY_URI%%/keys/*}"
KEY_NAME="$(echo "$KEY_URI" | cut -d '/' -f 5)"
KEY_VERSION="$(echo "$KEY_URI" | cut -d '/' -f 6)"

if [[ -z "$KEY_VERSION" || -z "$KEY_NAME" ]]; then
    echo "ERROR: Invalid versioned Key Vault key URI"
    exit 1
fi

echo "Configuring Databricks DBFS encryption"

az databricks workspace update \
    --name "$WORKSPACE_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --key-source Microsoft.KeyVault \
    --key-name "$KEY_NAME" \
    --key-vault "$KEY_VAULT_URI" \
    --key-version "$KEY_VERSION"

echo "Verifying DBFS encryption"

KEY_SOURCE=$(az databricks workspace show \
    --name "$WORKSPACE_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --query "parameters.encryption.value.keySource" \
    --output tsv)

if [[ "${KEY_SOURCE,,}" != "microsoft.keyvault" ]]; then
    echo "ERROR: DBFS CMK verification failed"
    echo "Actual key source: $KEY_SOURCE"
    exit 1
fi

echo "DBFS CMK encryption successfully configured"
