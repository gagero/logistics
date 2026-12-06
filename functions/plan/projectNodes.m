function [x, y, proj] = projectNodes(G)
%PROJECTNODES  Project the nodes of a road digraph to UTM metres.
%
%   [x, y, proj] = projectNodes(G)
%
%   G      digraph with G.Nodes.Lat and G.Nodes.Lon (degrees)
%   x, y   node coordinates in metres, one entry per node
%   proj   projcrs used, so stops can be projected the same way
%
%   The UTM zone comes from the mean longitude of the nodes (northern
%   hemisphere). Every function that needs metres goes through here, so the
%   snapping, the navGraph states and the A* heuristic all share one projection.

zone = floor((mean(G.Nodes.Lon) + 180) / 6) + 1;
proj = projcrs(32600 + zone);
[x, y] = projfwd(proj, G.Nodes.Lat, G.Nodes.Lon);
end
