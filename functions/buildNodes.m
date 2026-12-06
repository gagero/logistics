function [G, roads, V] = buildNodes(gt, opts)
%GEOTABLE2DIGRAPH  Build a routing digraph from an OpenStreetMap line geotable.
%
%   [G, roads, V] = geotable2digraph(gt)
%
%   gt     geotable from readgeotable(file, Layer="lines") with geographic
%          line shapes (needs a "highway" column; "oneway"/"junction" are read from
%          columns or, if absent, from the GDAL "other_tags" column)
%   G      digraph, edge weights in metres, largest strongly connected
%          component only
%            G.Nodes: Lat, Lon
%            G.Edges: EndNodes, Weight, Way, VStart, VEnd
%                     (Way = row index into roads; VStart/VEnd = first and
%                      last vertex of the edge in V, VStart > VEnd for reverse edges)
%   roads  the filtered table of drivable ways that G.Edges.Way refers to
%   V      [lat lon] of every vertex, used to draw the true road shape of an edge
%
%   Junctions are found by matching identical coordinates, because a
%   geotable does not carry OSM node IDs.
 
arguments
    gt table
    opts.Classes (1,:) string = ["motorway","trunk","primary","secondary", ...
        "tertiary","unclassified","residential","living_street", ...
        "motorway_link","trunk_link","primary_link","secondary_link", ...
        "tertiary_link"]
    opts.KeepLargest (1,1) logical = true      % false: keep all components (for diagnosis)
end
 
%% 1. Keep drivable road lines only
keepRow = ismember(string(gt.highway), opts.Classes);   % the "lines" layer only holds line shapes
roads = gt(keepRow, :);
hw    = string(roads.highway);
 
%% 2. One-way information per way
tags = strings(height(roads), 1);
if ismember("other_tags", string(roads.Properties.VariableNames))
    tags = string(roads.other_tags);
    tags(ismissing(tags)) = "";
end
%% 2b. Keep only ways open to motor vehicles (yes, designated, or not tagged)
% OSM access tags form a hierarchy: the most specific tag present decides
% (motorcar > motor_vehicle > vehicle > access), so access=no combined with
% motor_vehicle=yes is still open.
eff = strings(height(roads), 1);
for key = ["access", "vehicle", "motor_vehicle", "motorcar"]   % general to specific
    val = lower(tagValue(roads, tags, key));
    eff(val ~= "") = val(val ~= "");                           % more specific overwrites
end
open = eff == "" | eff == "yes" | eff == "designated";
roads = roads(open, :);
hw    = hw(open);
tags  = tags(open);
 
ow = lower(tagValue(roads, tags, "oneway"));
jn = lower(tagValue(roads, tags, "junction"));
 
% implicit one-ways in OSM
implicit = ow == "" & (hw == "motorway" | hw == "motorway_link" | ...
                       jn == "roundabout" | jn == "circular");
ow(implicit) = "yes";
 
fwdOnly = ismember(ow, ["yes","true","1"]);   % drivable in drawing direction only
bwdOnly = ismember(ow, ["-1","reverse"]);     % drivable against drawing direction only
 
%% 3. Flatten all ways into one vertex list
assert(isa(roads.Shape, "geolineshape"), "Expected geographic line shapes (geolineshape).");
n = height(roads);
% geolineshape has no Latitude/Longitude property; geotable2table returns the
% vertices of each line as a numeric vector in a cell (NaN-separated if multi-part)
T = geotable2table(roads(:, "Shape"), ["Latitude","Longitude"]);
latC = cellfun(@(x) x(:), T.Latitude,  "UniformOutput", false);
lonC = cellfun(@(x) x(:), T.Longitude, "UniformOutput", false);
clear T
way = repelem((1:n)', cellfun(@numel, latC));
lat = vertcat(latC{:});
lon = vertcat(lonC{:});
clear latC lonC
 
% multi-part lines contain NaN separators: start a new segment after each NaN
bad = isnan(lat) | isnan(lon);
seg = cumsum([true; (diff(way) ~= 0) | bad(1:end-1)]);
lat(bad) = [];  lon(bad) = [];  way(bad) = [];  seg(bad) = [];
 
%% 4. Identify junctions
% pack the coordinates (OSM resolution 1e-7 deg) into one int64 key; much faster than unique(...,"rows")
key = int64(round((lat + 90)  * 1e7)) * int64(4e9) + int64(round((lon + 180) * 1e7));
[~, ~, vid] = unique(key);
uses = accumarray(vid, 1);
 
newSeg = diff(seg) ~= 0;
isFirst = [true; newSeg];
isLast  = [newSeg; true];
keep = isFirst | isLast | uses(vid) > 1;      % segment ends + vertices shared by several ways
kIdx = find(keep);
 
%% 5. Edge lengths: sum of the segments between consecutive kept vertices
a = find(~newSeg);                            % vertex a and a+1 are in the same segment
b = a + 1;
R  = 6371008.8;                               % mean Earth radius in metres (haversine)
dLa = deg2rad(lat(b) - lat(a));
dLo = deg2rad(lon(b) - lon(a));
h = sin(dLa/2).^2 + cos(deg2rad(lat(a))) .* cos(deg2rad(lat(b))) .* sin(dLo/2).^2;
segLen = 2 * R * asin(sqrt(min(h, 1)));
 
chainOf  = cumsum(keep);                      % index of the kept vertex that starts each chain
chainLen = accumarray(chainOf(a), segLen, [numel(kIdx) 1]);
 
[~, firstOcc, nodeOfKept] = unique(vid(kIdx), "first");   % compact node IDs 1..N
 
m = find(seg(kIdx(1:end-1)) == seg(kIdx(2:end)));   % consecutive kept vertices in the same segment
u  = nodeOfKept(m);
v  = nodeOfKept(m + 1);
w  = chainLen(m);
wy = way(kIdx(m));
vs = kIdx(m);                                 % first and last vertex of each edge,
ve = kIdx(m + 1);                             % indices into the vertex list V returned below
 
ok = u ~= v;                                  % drop self-loops
u = u(ok);  v = v(ok);  w = w(ok);  wy = wy(ok);  vs = vs(ok);  ve = ve(ok);
 
%% 6. Directed edges
canF = ~bwdOnly(wy);                          % forward edge exists
canB = ~fwdOnly(wy);                          % reverse edge exists
s  = [u(canF);  v(canB)];
t  = [v(canF);  u(canB)];
W  = [w(canF);  w(canB)];
WY = [wy(canF); wy(canB)];
VS = [vs(canF); ve(canB)];                    % reverse edges run from ve back to vs
VE = [ve(canF); vs(canB)];
 
E = table([s t], W, WY, VS, VE, 'VariableNames', {'EndNodes','Weight','Way','VStart','VEnd'});
N = table(lat(kIdx(firstOcc)), lon(kIdx(firstOcc)), 'VariableNames', {'Lat','Lon'});
G = digraph(E, N);
 
%% 7. Keep the largest strongly connected component
bins = conncomp(G, "Type", "strong");
sizes = accumarray(bins(:), 1);
[~, big] = max(sizes);
fprintf("Strongly connected components: %d; the largest holds %d of %d nodes (%.1f%%)\n", ...
        numel(sizes), sizes(big), numnodes(G), 100 * sizes(big) / numnodes(G));
if opts.KeepLargest
    G = subgraph(G, bins == big);
end
 
V = [lat lon];                                % all vertices; edge geometry is V(VStart:step:VEnd, :)
end
 
function v = tagValue(tbl, tags, key)
% value of an OSM tag: a table column if it exists, otherwise parsed from the
% GDAL hstore string  "oneway"=>"yes","maxspeed"=>"50"
if ismember(key, string(tbl.Properties.VariableNames))
    v = string(tbl.(char(key)));
else
    v = string(regexp(tags, ['(?<="' char(key) '"=>")[^"]*'], 'match', 'once'));
end
v(ismissing(v)) = "";
end

%[appendix]{"version":"1.0"}
%---
