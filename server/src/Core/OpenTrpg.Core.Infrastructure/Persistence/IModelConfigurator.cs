using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence;

public interface IModelConfigurator
{
    void Configure(ModelBuilder modelBuilder);
}
