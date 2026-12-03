using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;

public sealed class Dnd5eModelConfigurator : IModelConfigurator
{
    public void Configure(ModelBuilder modelBuilder) =>
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(Dnd5eModelConfigurator).Assembly);
}
