function [G, ng, roads, gt] = bootstrapGraph(doSave)
arguments(Input)
	doSave logical
end

arguments(Output)
	G digraph
	ng navGraph
	roads table
    gt table
end

if ~isfile(MATFILENAME)
	gt = importMatMap; % lines, points
elseif ~exist("handle", "var")
	gt = load(MATFILENAME); % lines, points
end
if exist("points", "var") && exist("lines", "var")
	gt.points = points;
	gt.lines = lines;
	clear points lines;
elseif exist("point", "var") || exist("lines", "var")
	error("Parsing failed.");
end

% keep?
gt.points.highway(gt.points.highway == "Parkoló tábla") = "";
gt.points.highway(gt.points.highway == "via_ferrata") = "";

[G, roads] = buildNodes(gt);

% project to metres so the A* heuristic matches the edge weights
zone = floor((mean(G.Nodes.Lon) + 180) / 6) + 1;
proj = projcrs(32600 + zone); % UTM, northern hemisphere
[x, y] = projfwd(proj, G.Nodes.Lat, G.Nodes.Lon);
states = [x y];
ng = navGraph(states, G.Edges.EndNodes, Weight=G.Edges.Weight);

if doSave
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/digraph.mat", "G", "-v7.3");
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/navgraph.mat", "ng", "-v7.3"); %upload
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/rawroads.mat", "roads", "-v7.3");
end
end
