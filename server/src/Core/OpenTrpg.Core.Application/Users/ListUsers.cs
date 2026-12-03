using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

public sealed record ListUsersQuery(string? Search, int? Page, int? PageSize)
{
    public const int DefaultPageSize = 50;
    public const int MaxPageSize = 200;
}

public sealed class ListUsersQueryValidator : AbstractValidator<ListUsersQuery>
{
    public ListUsersQueryValidator()
    {
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.UserPageMin);
        RuleFor(x => x.PageSize)
            .InclusiveBetween(1, ListUsersQuery.MaxPageSize)
            .WithMessage(_ => string.Format(Strings.UserPageSizeRange, ListUsersQuery.MaxPageSize));
        RuleFor(x => x.Search).MaximumLength(200).WithMessage(_ => Strings.UserSearchTooLong);
    }
}

public sealed class ListUsersHandler(IUserRepository users)
{
    public async Task<PagedResult<UserDto>> HandleAsync(ListUsersQuery query, CancellationToken cancellationToken = default)
    {
        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? ListUsersQuery.DefaultPageSize;
        var search = string.IsNullOrWhiteSpace(query.Search) ? null : query.Search.Trim();

        var (items, total) = await users.SearchAsync(search, (page - 1) * pageSize, pageSize, cancellationToken);
        return new PagedResult<UserDto>(items.Select(UserDto.From).ToList(), total, page, pageSize);
    }
}
