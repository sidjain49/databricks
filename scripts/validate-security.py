
import json
import re
import time
import sys

with open(sys.argv[1], encoding="utf-8-sig") as file:
    result = json.load(file)

storage_count = 0
key_count = 0

for change in result.get("changes", []):
    resource = change.get("after") or {}
    resource_type = resource.get("type", "").lower()

    if resource_type == "microsoft.storage/storageaccounts":
        storage_count += 1
        name = resource.get("name", "")

        if not re.fullmatch(r"[a-z0-9]{3,24}", name):
            sys.exit(f"FAILED: Invalid storage name: {name}")

        print(f"PASSED: Storage naming: {name}")

    if resource_type == "microsoft.keyvault/vaults/keys":
        key_count += 1
        properties = resource.get("properties", {})
        expiry = properties.get("attributes", {}).get("exp")

        if type(expiry) is not int or expiry <= time.time():
            sys.exit("FAILED: Invalid key expiration")

        if properties.get("kty") != "RSA-HSM":
            sys.exit("FAILED: Key is not RSA-HSM")

        print(f"PASSED: Key expiration: {expiry}")
        print("PASSED: RSA-HSM key")

if storage_count == 0 or key_count == 0:
    sys.exit("FAILED: Required resource evidence missing")

print("Security validation completed successfully")
