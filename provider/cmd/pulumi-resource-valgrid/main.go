// Command pulumi-resource-valgrid is the Valgrid resource provider plugin
// that the Pulumi engine runs.
package main

import (
	"context"
	_ "embed"

	"github.com/pulumi/pulumi-terraform-bridge/v3/pkg/pf/tfbridge"

	valgrid "github.com/valgridhq/pulumi-valgrid/provider"
)

//go:embed schema.json
var pulumiSchema []byte

func main() {
	tfbridge.Main(context.Background(), "valgrid", valgrid.Provider(),
		tfbridge.ProviderMetadata{PackageSchema: pulumiSchema})
}
