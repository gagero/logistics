function [lat, lon] = routeGeometry(G, V, edges)
%ROUTEGEOMETRY  Latitude/longitude polyline of a route along the real road shapes.
%
%   [lat, lon] = routeGeometry(G, V, edges)
%
%   G       digraph from geotable2digraph (needs G.Edges.VStart / VEnd)
%   V       vertex list [lat lon] (third output of geotable2digraph)
%   edges   rows of G.Edges in travel order (route.Edges)
%   lat,lon column vectors; consecutive edges join at their shared vertex
 
arguments
    G digraph
    V (:,2) double
    edges double
end
 
vs = G.Edges.VStart(edges);
ve = G.Edges.VEnd(edges);
latC = cell(numel(edges), 1);
lonC = cell(numel(edges), 1);
for j = 1:numel(edges)
    idx = vs(j):sign(ve(j) - vs(j)):ve(j);       % runs backwards for reverse edges
    latC{j} = V(idx, 1);
    lonC{j} = V(idx, 2);
end
lat = vertcat(latC{:});
lon = vertcat(lonC{:});
end