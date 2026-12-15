---
title: Valgrid Installation & Configuration
meta_desc: How to set up credentials to use the Valgrid provider for Pulumi.
layout: package
---

## Installation

The Valgrid provider is available as a package in each Pulumi language:

* JavaScript/TypeScript: [`@valgridhq/pulumi-valgrid`](https://www.npmjs.com/package/@valgridhq/pulumi-valgrid)
* Python: [`pulumi-valgrid`](https://pypi.org/project/pulumi-valgrid/)
* Go: [`github.com/valgridhq/pulumi-valgrid/sdk/go/valgrid`](https://pkg.go.dev/github.com/valgridhq/pulumi-valgrid/sdk/go/valgrid)
* .NET: [`Valgridhq.Valgrid`](https://www.nuget.org/packages/Valgridhq.Valgrid)

Pulumi YAML programs need no package. The Pulumi CLI downloads the provider plugin from the
[GitHub releases](https://github.com/valgridhq/pulumi-valgrid/releases) on the first `pulumi up`.

## Credentials

The provider authenticates with a Valgrid API token. Create one in the Valgrid control panel under **API tokens**,
or with `vg create token`, and give it the permissions of what Pulumi should manage, such as `namespace:write`,
`zone:write` and `agent:write`. Then use either an environment variable:

```bash
export VALGRID_API_KEY=vgt_...
```

or secret stack configuration:

```bash
pulumi config set valgrid:apiKey vgt_... --secret
```

## Configuration options

| Option | Environment variable | Required | Description |
| --- | --- | --- | --- |
| `valgrid:apiKey` | `VALGRID_API_KEY` | Yes | Valgrid API token. Its permissions limit what the provider can manage. |
| `valgrid:endpoint` | `VALGRID_API_URL` | No | URL of the Valgrid API. Defaults to `https://api.valgrid.io`. |
