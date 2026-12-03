using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Systems;

public interface IGameSystemRegistry
{
    IReadOnlyList<IGameSystem> All { get; }

    IGameSystem Default { get; }

    IGameSystem? Find(string id);
}

public sealed class GameSystemRegistry : IGameSystemRegistry
{
    public GameSystemRegistry(IEnumerable<IGameSystem> systems)
    {
        var all = new List<IGameSystem>();
        foreach (var system in systems)
        {
            if (all.Any(s => string.Equals(s.Id, system.Id, StringComparison.OrdinalIgnoreCase)))
            {
                throw new InvalidOperationException($"The game system '{system.Id}' is registered twice.");
            }

            all.Add(system);
        }

        if (all.Count == 0)
        {
            throw new InvalidOperationException("No game system is registered.");
        }

        All = all;
        Default = all.FirstOrDefault(s => s.Id == Campaign.DefaultSystemId) ?? all[0];
    }

    public IReadOnlyList<IGameSystem> All { get; }

    public IGameSystem Default { get; }

    public IGameSystem? Find(string id) =>
        All.FirstOrDefault(s => string.Equals(s.Id, id.Trim(), StringComparison.OrdinalIgnoreCase));
}
