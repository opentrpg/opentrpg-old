namespace OpenTrpg.Core.Application.Systems;

public sealed record GameSystemDto(string Id, string Name, string Version, bool IsDefault, ItemCatalogInfo Items, IReadOnlyList<ConditionAtomInfo> Conditions);

public sealed class ListSystemsHandler(IGameSystemRegistry registry)
{
    public IReadOnlyList<GameSystemDto> Handle() =>
        registry.All
            .Select(s => new GameSystemDto(s.Id, s.Info.Name, s.Info.Version, ReferenceEquals(s, registry.Default), s.Items.Describe(), s.DescribeConditions()))
            .ToList();
}
