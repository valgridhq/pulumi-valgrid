import pulumi
import pulumi_valgrid as valgrid

# Names are unique per stack, so several stacks can share one tenant.
stack = pulumi.get_stack()

production = valgrid.Namespace("production", name=f"production-py-{stack}", description="Production DNS")

corp = valgrid.Zone(
    "corp",
    namespace_id=production.id,
    name="corp.internal",
    soa={"hostmaster": "dns-admin.corp.internal", "ttl": 3600},
)

valgrid.Rrset("www", zone_id=corp.id, name="www", type="A", records=["10.0.0.10", "10.0.0.11"])
valgrid.Rrset("spf", zone_id=corp.id, type="TXT", records=["v=spf1 -all"])

dc1 = valgrid.Agent("dc1", namespace_id=production.id, name="dc1-bind")

pulumi.export("zone_id", corp.id)
pulumi.export("agent_credential", dc1.credential)
