function route = planRouteNavGraph(N, stops)
%PLANROUTENAVGRAPH  Route through stops in a given order using A* on a navGraph.
%
%   route = planRouteNavGraph(N, stops)
%
%   N       struct from makeNavGraph(G)
%   stops   node numbers of G in visiting order: start, waypoints, destination
%
%   route has the same fields as planRouteDigraph, so plotRoute works for both:
%     Nodes, Edges (rows of G.Edges), Length_m, Method = "navGraph A*"
%   plus
%     ExploredStates  number of states A* explored on each leg
 
arguments
    N struct
    stops double
end
stops = stops(:);
nLegs = numel(stops) - 1;
if nLegs < 1
    error("planRouteNavGraph:tooFewStops", "Give at least a start and a destination.");
end
 
nodes    = stops(1);
edges    = zeros(1, 0);
explored = zeros(nLegs, 1);
total    = 0;
for i = 1:nLegs
    [~, info] = plan(N.Planner, stops(i), stops(i+1));
    if ~info.IsPathFound
        error("planRouteNavGraph:noRoute", "No route for leg %d (stop %d to stop %d).", i, i, i+1);
    end
    ids = info.PathStateIDs(:)';                 % node numbers of G along the path
 
    k = findedge(N.EdgeLookup, ids(1:end-1), ids(2:end));
    if any(k == 0)
        error("planRouteNavGraph:edgeMissing", "A step of the path has no matching edge in the graph.");
    end
    legEdges = N.EdgeLookup.Edges.Weight(k);     % weight holds the row of G.Edges
 
    nodes    = [nodes, ids(2:end)];              %#ok<AGROW>
    edges    = [edges, legEdges(:)'];            %#ok<AGROW>
    explored(i) = info.NumExploredStates;
    total    = total + info.PathCost;
end
 
route.Nodes          = nodes;
route.Edges          = edges;
route.Length_m       = total;
route.Method         = "navGraph A*";
route.ExploredStates = explored;
end