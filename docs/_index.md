---
title: Valgrid
meta_desc: Provides an overview of the Valgrid provider for Pulumi.
layout: package
---

The Valgrid provider manages your internal DNS in [Valgrid](https://valgrid.io) as code: namespaces, zones,
records, the agents that serve them, and the teams, users and API tokens of your account. It must be configured
with a Valgrid API token; see [Installation & Configuration](./installation-configuration).

## Example

{{< chooser language "typescript,python,go,csharp,yaml" >}}
{{% choosable language typescript %}}

```typescript
import * as valgrid from "@valgridhq/pulumi-valgrid";

const production = new valgrid.Namespace("production", { name: "production" });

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

// The agent that serves the namespace; its credential is a secret.
const dc1 = new valgrid.Agent("dc1", { namespaceId: production.id, name: "dc1-bind" });
export const agentCredential = dc1.credential;
```

{{% /choosable %}}
{{% choosable language python %}}

```python
import pulumi
import pulumi_valgrid as valgrid

production = valgrid.Namespace("production", name="production")

corp = valgrid.Zone("corp", namespace_id=production.id, name="corp.internal")

valgrid.Rrset("www", zone_id=corp.id, name="www", type="A", records=["10.0.0.10", "10.0.0.11"])

# The agent that serves the namespace; its credential is a secret.
dc1 = valgrid.Agent("dc1", namespace_id=production.id, name="dc1-bind")
pulumi.export("agent_credential", dc1.credential)
```

{{% /choosable %}}
{{% choosable language go %}}

```go
package main

import (
	"github.com/pulumi/pulumi/sdk/v3/go/pulumi"
	"github.com/valgridhq/pulumi-valgrid/sdk/go/valgrid"
)

func main() {
	pulumi.Run(func(ctx *pulumi.Context) error {
		production, err := valgrid.NewNamespace(ctx, "production", &valgrid.NamespaceArgs{
			Name: pulumi.String("production"),
		})
		if err != nil {
			return err
		}
		corp, err := valgrid.NewZone(ctx, "corp", &valgrid.ZoneArgs{
			NamespaceId: production.ID(),
			Name:        pulumi.String("corp.internal"),
		})
		if err != nil {
			return err
		}
		_, err = valgrid.NewRrset(ctx, "www", &valgrid.RrsetArgs{
			ZoneId:  corp.ID(),
			Name:    pulumi.String("www"),
			Type:    pulumi.String("A"),
			Records: pulumi.StringArray{pulumi.String("10.0.0.10"), pulumi.String("10.0.0.11")},
		})
		if err != nil {
			return err
		}
		// The agent that serves the namespace; its credential is a secret.
		dc1, err := valgrid.NewAgent(ctx, "dc1", &valgrid.AgentArgs{
			NamespaceId: production.ID(),
			Name:        pulumi.String("dc1-bind"),
		})
		if err != nil {
			return err
		}
		ctx.Export("agentCredential", dc1.Credential)
		return nil
	})
}
```

{{% /choosable %}}
{{% choosable language csharp %}}

```csharp
using System.Collections.Generic;
using Pulumi;
using Valgrid = Valgridhq.Valgrid;

return await Deployment.RunAsync(() =>
{
    var production = new Valgrid.Namespace("production", new() { Name = "production" });

    var corp = new Valgrid.Zone("corp", new()
    {
        NamespaceId = production.Id,
        Name = "corp.internal",
    });

    new Valgrid.Rrset("www", new()
    {
        ZoneId = corp.Id,
        Name = "www",
        Type = "A",
        Records = { "10.0.0.10", "10.0.0.11" },
    });

    // The agent that serves the namespace; its credential is a secret.
    var dc1 = new Valgrid.Agent("dc1", new() { NamespaceId = production.Id, Name = "dc1-bind" });

    return new Dictionary<string, object?> { ["agentCredential"] = dc1.Credential };
});
```

{{% /choosable %}}
{{% choosable language yaml %}}

```yaml
resources:
  production:
    type: valgrid:Namespace
    properties:
      name: production
  corp:
    type: valgrid:Zone
    properties:
      namespaceId: ${production.id}
      name: corp.internal
  www:
    type: valgrid:Rrset
    properties:
      zoneId: ${corp.id}
      name: www
      type: A
      records: [10.0.0.10, 10.0.0.11]
  dc1:
    type: valgrid:Agent
    properties:
      namespaceId: ${production.id}
      name: dc1-bind
outputs:
  agentCredential: ${dc1.credential}
```

{{% /choosable %}}
{{< /chooser >}}

## Names and records

- Record names are relative to the zone: `www`, `_sip._tcp`, or `@` for the zone apex.
- Zone and record names ignore letter case, and zone names ignore a trailing dot, so `Corp.Internal.` and
  `corp.internal` are the same zone.
- Records use zone file syntax. Target names without a trailing dot are relative to the zone.
- An `Rrset` holds every record of one name and type. Records added outside Pulumi are removed on the next update.
- Agent and API token credentials are shown by Valgrid only once, so Pulumi keeps them in the stack state as
  secrets.
