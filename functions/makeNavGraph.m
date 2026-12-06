function N = makeNavGraph(G)
%MAKENAVGRAPH  Build a navGraph and an A* planner from a road digraph.
%
%   N = makeNavGraph(G)
%
%   Needs Navigation Toolbox. Build once and reuse N for many routes.
%
%   N is a struct with fields
%     NavGraph    navGraph; state i is node i of G, states are UTM metres
%     Planner     plannerAStar using Euclidean distance as heuristic
%     EdgeLookup  digraph whose edge Weight holds the matching row of G.Edges,
%                 used to turn a path of nodes back into edges of G
%
%   Parallel edges are reduced to the cheapest one (navGraph is documented as
%   having no self-loops; whether it accepts parallel links is not confirmed).
%   Do not name a workspace variable "nav": it would hide the nav package
%   used by the heuristic below.
 
arguments
    G digraph
end
 
[x, y] = projectNodes(G);
states = [x y];
 
E = G.Edges.EndNodes;
W = G.Edges.Weight;
 
[~, ord] = sort(W);                              % cheapest first
[~, ia]  = unique(E(ord, :), "rows", "stable");  % first occurrence of each node pair = cheapest
keepE    = sort(ord(ia));                        % rows of G.Edges that are kept
 
navG    = navGraph(states, E(keepE, :), Weight=W(keepE));
planner = plannerAStar(navG, HeuristicCostFcn=@nav.algs.distanceEuclidean);
 
N.NavGraph   = navG;
N.Planner    = planner;
N.EdgeLookup = digraph(E(keepE, 1), E(keepE, 2), keepE, numnodes(G));
end