using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IUserRepository
{
    Task<User?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<User?> GetByEmailAsync(string normalizedEmail, CancellationToken cancellationToken = default);

    Task<bool> EmailExistsAsync(string normalizedEmail, CancellationToken cancellationToken = default);

    Task<bool> AnyAsync(CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<User> Items, int Total)> SearchAsync(string? search, int skip, int take, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<User>> SearchActiveAsync(string term, int take, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<Guid, string>> GetDisplayNamesAsync(IReadOnlyCollection<Guid> ids, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<User>> ListForExportAsync(IReadOnlyCollection<Guid>? ids, CancellationToken cancellationToken = default);

    Task<IReadOnlySet<string>> FindExistingEmailsAsync(IReadOnlyCollection<string> normalizedEmails, CancellationToken cancellationToken = default);

    void Add(User user);
}
