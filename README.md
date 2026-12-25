# Valgrid Pulumi provider

Manage [Valgrid](https://valgrid.io) internal DNS as code with Pulumi: namespaces, zones, records, agents, teams,
users and API tokens, in TypeScript, JavaScript, Python, Go, C# or YAML.

```typescript
import * as valgrid from "@valgridhq/pulumi-valgrid";

const production = valgrid.getNamespaceOutput({ name: "Default" });

const corp = new valgrid.Zone("corp", {
    namespaceId: production.id,
    name: "corp.internal",
});

new valgrid.Rrset("www", {
    zoneId: corp.id,
    name: "www",
    type: "A",
    records: ["10.0.0.10", "10.0.0.11"],
});
```

## Install

| Language | Package |
| --- | --- |
| TypeScript, JavaScript | `npm install @valgridhq/pulumi-valgrid` |
| Python | `pip install pulumi-valgrid` |
| Go | `go get github.com/valgridhq/pulumi-valgrid/sdk/go/valgrid` |
| .NET | `dotnet add package Valgridhq.Valgrid` |
| YAML | nothing to install: use the `valgrid:` resource types |

The Pulumi CLI downloads the provider plugin itself on the first `pulumi up`.

## Configure

Create an API token in the Valgrid control panel under API tokens, or with `vg create token`, with the
permissions of what Pulumi should manage, such as `namespace:write` and `zone:write`. Then set it as an
environment variable:

```shell
export VALGRID_API_KEY=vgt_...
```

or as secret stack configuration:

```shell
pulumi config set valgrid:apiKey vgt_... --secret
```

| Setting | Environment variable | Default |
| --- | --- | --- |
| `valgrid:apiKey` | `VALGRID_API_KEY` | none, required |
| `valgrid:endpoint` | `VALGRID_API_URL` | `https://api.valgrid.io` |

## Resources

| Resource | What it is |
| --- | --- |
| `Namespace` | A separate DNS configuration, such as production or staging |
| `Zone` | A DNS zone in a namespace, such as `corp.internal` |
| `Rrset` | All records of one name and type in a zone, such as the A records of `www` |
| `Agent` | A DNS server that loads a namespace's configuration; its `credential` is a secret |
| `Team` | A group of users |
| `User` | A person in your Valgrid account |
| `ApiToken` | An API token of the user whose token Pulumi uses; its `credential` is a secret |
| `AlertChannel` | An email address, Slack or Microsoft Teams webhook, or PagerDuty key for alerts; webhooks and keys are secrets |
| `Check` | A check, run by your agents, that an internal name resolves and answers |
| `Webhook` | An HTTPS endpoint that gets your events as signed webhooks; `secret` is a secret |

Each has a lookup function (`getNamespace`, `getZone`, `getRrset`, `getTeam`, `getUser`) to use objects that
Pulumi doesn't manage. Credentials and the API key are stored in the Pulumi state as secrets.

Existing objects can be adopted with `pulumi import`, using the same IDs as the Terraform provider, for example
`pulumi import valgrid:index/zone:Zone corp <zone id>`.

## Development

The provider is generated from the [Valgrid Terraform provider](https://github.com/valgridhq/terraform-provider-valgrid)
with the Pulumi Terraform bridge, so both behave the same. It is developed in the Valgrid monorepo and published
here on each release, so pull requests to this repository are ported there by the maintainers.

## Licence

[Apache-2.0](LICENSE). The bridged Terraform provider is [MPL-2.0](https://github.com/valgridhq/terraform-provider-valgrid/blob/main/LICENSE).
