// Command pulumi-tfgen-valgrid generates the Pulumi schema and the language
// SDKs from the Valgrid Terraform provider. Run it through the Makefile.
package main

import (
	"github.com/pulumi/pulumi-terraform-bridge/v3/pkg/pf/tfgen"

	valgrid "github.com/valgridhq/pulumi-valgrid/provider"
)

func main() {
	tfgen.Main("valgrid", valgrid.Provider())
}
