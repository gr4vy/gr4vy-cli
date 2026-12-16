## gr4vy transactions cancel

Cancel transaction

### Synopsis

Cancel transaction

Cancels a pending transaction. If the transaction was successfully authorized, or was already captured, the cancel will not be processed.

```
gr4vy transactions cancel <transaction-id> [flags]
```

### Options

```
  -h, --help[=true|false]        help for cancel
      --idempotency-key string   unique key to make the request idempotent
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

* [gr4vy transactions](gr4vy_transactions.md)	 - Manage transactions

