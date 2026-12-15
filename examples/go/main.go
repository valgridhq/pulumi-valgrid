package main

import (
	"github.com/pulumi/pulumi/sdk/v3/go/pulumi"

	"github.com/valgridhq/pulumi-valgrid/sdk/go/valgrid"
)

func main() {
	pulumi.Run(func(ctx *pulumi.Context) error {
		// Names are unique per stack, so several stacks can share one tenant.
		production, err := valgrid.NewNamespace(ctx, "production", &valgrid.NamespaceArgs{
			Name:        pulumi.String("production-go-" + ctx.Stack()),
			Description: pulumi.String("Production DNS"),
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
		ctx.Export("zoneId", corp.ID())
		return nil
	})
}
