import * as pulumi from "@pulumi/pulumi";
import * as valgrid from "@valgridhq/pulumi-valgrid";

// Names are unique per stack, so several stacks can share one tenant.
const stack = pulumi.getStack();

const production = new valgrid.Namespace("production", {
    name: `production-${stack}`,
    description: "Production DNS",
});

const corp = new valgrid.Zone("corp", {
    namespaceId: production.id,
    name: "corp.internal",
    description: "Office and server names",
    soa: { hostmaster: "dns-admin.corp.internal", ttl: 3600 },
});

// A records for www.corp.internal.
new valgrid.Rrset("www", {
    zoneId: corp.id,
    name: "www",
    type: "A",
    ttl: 300,
    records: ["10.0.0.10", "10.0.0.11"],
});

// MX records at the zone apex: name defaults to "@".
new valgrid.Rrset("mail", {
    zoneId: corp.id,
    type: "MX",
    records: ["10 mail1", "20 mail2.corp.internal."],
});

// One A record per host, from a plain map.
const hosts: Record<string, string> = { db1: "10.0.1.21", db2: "10.0.1.22" };
for (const [host, address] of Object.entries(hosts)) {
    new valgrid.Rrset(host, { zoneId: corp.id, name: host, type: "A", records: [address] });
}

// The agent that serves this namespace. Its credential is a Pulumi secret.
const dc1 = new valgrid.Agent("dc1", { namespaceId: production.id, name: "dc1-bind" });

const network = new valgrid.Team("network", { name: `network-${stack}` });

const ci = new valgrid.ApiToken("ci", {
    description: `Deploy pipeline (${stack})`,
    permissions: ["zone:read", "zone:write"],
});

// Look up what already exists, such as the tenant's Default namespace.
const defaultNamespace = valgrid.getNamespaceOutput({ name: "Default" });

export const zoneId = corp.id;
export const agentCredential = dc1.credential;
export const ciToken = ci.credential;
export const networkTeamId = network.id;
export const defaultNamespaceId = defaultNamespace.id;
