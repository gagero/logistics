function [nGroups, largest, grp] = waygroups(tbl)
%WAYGROUPS  Count groups of line ways that touch each other (share a vertex).
%
%   [nGroups, largest, grp] = waygroups(tbl)
%
%   tbl      geotable of line shapes (geographic), e.g. the OSM "lines" layer
%   nGroups  number of separate groups of connected ways
%   largest  number of ways in the biggest group
%   grp      group number of every row of tbl
%
%   A well-connected road network gives a small nGroups and a largest group
%   that holds most of the ways.

T = geotable2table(tbl(:, "Shape"), ["Latitude","Longitude"]);
latC = cellfun(@(x) x(:), T.Latitude,  "UniformOutput", false);
lonC = cellfun(@(x) x(:), T.Longitude, "UniformOutput", false);

n   = height(tbl);
way = repelem((1:n)', cellfun(@numel, latC));
la  = vertcat(latC{:});
lo  = vertcat(lonC{:});

ok = ~isnan(la) & ~isnan(lo);
[~, ~, vid] = unique(round([la(ok) lo(ok)] * 1e7), "rows");
w = way(ok);

% consecutive entries (after sorting by vertex) with the same vertex belong to ways that touch
[vs, order] = sort(vid);
ws   = w(order);
same = find(vs(2:end) == vs(1:end-1)) + 1;

Gw  = graph(ws(same-1), ws(same), ones(numel(same), 1), n);
grp = conncomp(Gw);

nGroups = max(grp);
largest = max(accumarray(grp(:), 1));
end
