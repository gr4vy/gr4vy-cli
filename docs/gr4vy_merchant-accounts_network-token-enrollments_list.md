## gr4vy merchant-accounts network-token-enrollments list

List network token enrollments

### Synopsis

List network token enrollments

List the network token enrollments of a merchant account, newest first.

```
gr4vy merchant-accounts network-token-enrollments list <merchant-account-id> [flags]
```

### Options

```
      --cursor string       pagination cursor
  -h, --help[=true|false]   help for list
      --limit int           maximum number of items to return
```

### Options inherited from parent commands

```
      --compact[=true|false]         compact single-line JSON output
      --config string                path to the config file (env: GR4VY_CONFIG)
      --debug[=true|false]           print debug information to stderr
      --id string                    Gr4vy instance id used for the API host (env: GR4VY_ID)
      --merchant-account-id string   merchant account id (env: GR4VY_MERCHANT_ACCOUNT_ID)
  -o, --output string                output format: json|yaml|table (env: GR4VY_OUTPUT)
      --profile string               configuration profile to use (env: GR4VY_PROFILE)
      --server string                server environment: sandbox|production (env: GR4VY_SERVER)
      --timeout duration             per-request timeout, e.g. 30s
      --token string                 pre-generated bearer token; skips JWT signing (env: GR4VY_TOKEN)
```

### SEE ALSO

* [gr4vy merchant-accounts network-token-enrollments](gr4vy_merchant-accounts_network-token-enrollments.md)	 - Manage merchant-accounts network-token-enrollments

