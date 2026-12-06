function [stops, snapDist] = snapToNodes(G, stopsLL, maxDist)
%SNAPTONODES  Snap [lat lon] points to the nearest node of a road digraph.
%
%   [stops, snapDist] = snapToNodes(G, stopsLL)
%   [stops, snapDist] = snapToNodes(G, stopsLL, maxDist)
%
%   G         digraph from geotable2digraph
%   stopsLL   N-by-2 matrix, one [lat lon] row per stop (WGS84 degrees)
%   maxDist   error if a stop is further than this from any node (m), default 2000
%   stops     N-by-1 node numbers of G
%   snapDist  N-by-1 distance from each stop to its node in metres
%
%   Brute-force nearest search: fast for a few stops, slow for thousands.

arguments
	G digraph
	stopsLL (:,2) double
	maxDist (1,1) double = 2000
end

[x, y, proj] = projectNodes(G);
[sx, sy] = projfwd(proj, stopsLL(:,1), stopsLL(:,2));

stops    = zeros(size(sx));
snapDist = zeros(size(sx));
for i = 1:numel(sx)
	[d2, stops(i)] = min((x - sx(i)).^2 + (y - sy(i)).^2);
	snapDist(i) = sqrt(d2);
end

far = snapDist > maxDist;
if any(far)
	error("snapToNodes:farStop", ...
		"Stop(s) %s are more than %g m from the network (distances in m: %s)", ...
		mat2str(find(far)'), maxDist, mat2str(round(snapDist')));
end
end
