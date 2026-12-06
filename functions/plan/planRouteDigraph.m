function route = planRouteDigraph(G, stops)
%PLANROUTEDIGRAPH  Shortest route through stops in a given order (Dijkstra).
%
%   route = planRouteDigraph(G, stops)
%
%   G       digraph from geotable2digraph (Weight = length in metres)
%   stops   node numbers of G in visiting order: start, waypoints, destination
%
%   route is a struct with fields
%     Nodes     node numbers along the whole route (row vector)
%     Edges     rows of G.Edges used by the route (row vector)
%     Length_m  total length in metres
%     Method    "digraph shortestpath"
%   plotRoute draws it.
 
arguments
    G digraph
    stops double
end
stops = stops(:);
nLegs = numel(stops) - 1;
if nLegs < 1
    error("planRouteDigraph:tooFewStops", "Give at least a start and a destination.");
end
 
nodes = stops(1);
edges = zeros(1, 0);
for i = 1:nLegs
    [p, len, e] = shortestpath(G, stops(i), stops(i+1));
    if isempty(p) || isinf(len)
        error("planRouteDigraph:noRoute", "No route for leg %d (stop %d to stop %d).", i, i, i+1);
    end
    nodes = [nodes, p(2:end)];     %#ok<AGROW>  skip the joining node, it is already there
    edges = [edges, e(:)'];        %#ok<AGROW>
end
 
route.Nodes    = nodes;
route.Edges    = edges;
route.Length_m = sum(G.Edges.Weight(edges));
route.Method   = "digraph shortestpath";
end