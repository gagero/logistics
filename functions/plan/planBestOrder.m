function route = planBestOrder(G, stops)
%PLANBESTORDER  Shortest route that visits all stops, with the first stop fixed as the start.
%
%   route = planBestOrder(G, stops)
%
%   G       digraph from geotable2digraph (Weight = length in metres)
%   stops   node numbers of G; stops(1) is the start, the others can be
%           visited in any order (the last one of the best order is the destination)
%
%   route is a struct with fields
%     Order      stop numbers (rows of stops) in the best visiting order
%     StopNodes  node numbers of the stops in that order
%     Nodes      node numbers along the whole route
%     Edges      rows of G.Edges used by the route
%     Length_m   total length in metres
%     Method     "digraph shortestpath, best order"
%   Plot it with
%     plotRoute(G, V, route, stopsLL(route.Order, :))
%
%   All orders of the other stops are compared on a table of leg lengths
%   (brute force, (n-1)! orders), and only the winning route is built. The
%   limit is 10 stops. Most of the time goes into the shortest-path searches
%   between the stops, so it grows with the number of stops, not with (n-1)!.

arguments
	G digraph
	stops double
end
stops = stops(:);
n = numel(stops);
if n < 2
	error("planBestOrder:tooFewStops", "Give at least a start and one more stop.");
end
if n > 10
	error("planBestOrder:tooMany", "%d stops give %d orders; the limit is 10 stops.", n, factorial(n - 1));
end

%% Length of the shortest path between every pair of stops
try
	D = distances(G, stops, stops);               % one search per stop; needs a recent release
catch
	D = inf(n, n);                                % fallback: one search per pair
	for i = 1:n
		for j = 1:n
			if i == j
				D(i, j) = 0;
			else
				[~, D(i, j)] = shortestpath(G, stops(i), stops(j));
			end
		end
	end
end

%% Cheapest order of the stops (start fixed in front)
order = bestStopOrder(D);

%% Build only the winning route
nodes = stops(order(1));
edges = zeros(1, 0);
for k = 1:n - 1
	[p, ~, e] = shortestpath(G, stops(order(k)), stops(order(k+1)));
	nodes = [nodes, p(2:end)];
	edges = [edges, e(:)'];
end

route.Order = order;
route.StopNodes = stops(order)';
route.Nodes = nodes;
route.Edges = edges;
route.Length_m = sum(G.Edges.Weight(edges));
route.Method = "digraph shortestpath, best order";
end
