## gr4vy merchant-accounts network-token-enrollments create

Create network token enrollment

### Synopsis

Create network token enrollment

Enroll a merchant account with a card scheme for network tokens. A rejection or timeout from the provider is not an HTTP error: the enrollment is returned with a `failed` status and an `error_code`.

```
gr4vy merchant-accounts network-token-enrollments create <merchant-account-id> [flags]
```

### Options

```
      --data string         request body as JSON: inline, @file, or - for stdin (CreateNetworkTokenEnrollmentBody)
  -h, --help[=true|false]   help for create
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

